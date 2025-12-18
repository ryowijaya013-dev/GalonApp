import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import '../../app/routes/app_pages.dart';
import 'package:galon/controllers/depo_controller.dart';

// Handler Background (Wajib Top Level)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('🌙 Background Message: ${message.messageId}');
  // Pastikan Firebase di-init jika perlu akses database di background (opsional)
  // await Firebase.initializeApp();
}

class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
    'galon_channel',
    'Galon Notifications',
    description: 'Notifikasi promo dan status pesanan galon',
    importance: Importance.max,
    playSound: true,
    // Pastikan file glug_glug.mp3 ada di android/app/src/main/res/raw/
    sound: RawResourceAndroidNotificationSound('glug_glug'),
  );

  static Future<void> init() async {
    // 1. Request Permission
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    print('Izin Notifikasi: ${settings.authorizationStatus}');

    // 2. Enable Auto Init
    await _fcm.setAutoInitEnabled(true);

    // 3. Debug Info
    print('🖥️ Platform: ${kIsWeb ? "web" : defaultTargetPlatform}');

    // 4. Robust Token Fetching (with Retries)
    Future<String?> getTokenWithRetries({int attempts = 5}) async {
      for (int i = 0; i < attempts; i++) {
        try {
          final t = await _fcm.getToken();
          if (t != null && t.isNotEmpty) return t;
        } catch (e) {
          print('⚠️ Error getting token (attempt ${i + 1}): $e');
        }
        await Future.delayed(const Duration(seconds: 2));
      }
      return null;
    }

    String? token = await getTokenWithRetries();
    if (token == null) {
      print('❌ FCM token unavailable after retries.');
    } else {
      print('🔥 FCM Token: $token');
    }

    // 5. Listener Token Refresh
    _fcm.onTokenRefresh.listen((newToken) {
      print('🔥 FCM Token Refreshed: $newToken');
    });

    // 6. Setup Background Handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 7. Init Local Notification
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();

    await _local.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (details) {
        final payload = details.payload;
        if (payload != null) {
          try {
            _handleNavigation(jsonDecode(payload));
          } catch (e) {
            print('⚠️ Failed to handle payload: $e');
          }
        } else {
          _handleNavigation({});
        }
      },
    );

    // 8. Handle App Launch from Notification (Terminated State for Local Notif)
    try {
      final NotificationAppLaunchDetails? launchDetails =
          await _local.getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp ?? false) {
        final payload = launchDetails?.notificationResponse?.payload;
        if (payload != null) {
          _handleNavigation(jsonDecode(payload));
        }
      }
    } catch (e) {
      print('⚠️ Error checking launch details: $e');
    }

    // 9. Create Channel (Safe Mode)
    // Mencoba membuat channel dengan custom sound, jika gagal (file hilang), buat channel default
    try {
      await _local
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_androidChannel);
    } catch (e) {
      print('⚠️ Failed to create custom channel: $e. Using fallback.');
      final fallbackChannel = AndroidNotificationChannel(
        _androidChannel.id,
        _androidChannel.name,
        description: _androidChannel.description,
        importance: _androidChannel.importance,
        playSound: true, // Default system sound
      );
      await _local
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(fallbackChannel);
    }

    // 10. Foreground Handler
    FirebaseMessaging.onMessage.listen((RemoteMessage msg) async {
      print('☀️ Foreground Message: ${msg.notification?.title}');

      RemoteNotification? notification = msg.notification;
      String? title = notification?.title ?? msg.data['title'];
      String? body = notification?.body ?? msg.data['body'];

      if ((title != null && title.isNotEmpty) ||
          (body != null && body.isNotEmpty)) {
        // Tampilkan notifikasi lokal
        await showLocalNotification(
          title ?? 'Notifikasi',
          body ?? '',
          payload: jsonEncode(msg.data),
        );
      }
    });

    // 11. Background Opened Handler (Stream)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage msg) {
      print('🚀 Background Notification Clicked');
      _handleNavigation(msg.data);
    });

    // 12. Terminated Handler (Initial Message)
    final initialMsg = await _fcm.getInitialMessage();
    if (initialMsg != null) {
      print('💀 Terminated Notification Clicked');
      Future.delayed(const Duration(seconds: 1), () {
        _handleNavigation(initialMsg.data);
      });
    }
  }

  // ===================== HELPER: SHOW LOCAL NOTIFICATION =====================
  // Method ini dipanggil oleh Foreground Handler DAN DepoController (untuk simulasi)
  static Future<void> showLocalNotification(String title, String body,
      {String? payload}) async {
    try {
      await _local.show(
        DateTime.now().millisecond, // ID unik
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _androidChannel.id,
            _androidChannel.name,
            channelDescription: _androidChannel.description,
            icon: '@mipmap/ic_launcher',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            // Coba panggil sound custom
            sound: const RawResourceAndroidNotificationSound('glug_glug'),
          ),
        ),
        payload: payload ?? jsonEncode({'type': 'simulation'}),
      );
    } catch (e) {
      print('⚠️ Failed to show with custom sound: $e. Retrying default.');
      // Fallback: Tampilkan tanpa custom sound jika file tidak ditemukan
      try {
        await _local.show(
          DateTime.now().millisecond,
          title,
          body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              _androidChannel.id,
              _androidChannel.name,
              channelDescription: _androidChannel.description,
              icon: '@mipmap/ic_launcher',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true, // Suara default HP
            ),
          ),
          payload: payload,
        );
      } catch (e2) {
        print('❌ Failed to show notification: $e2');
      }
    }
  }

  // ===================== NAVIGATION LOGIC =====================
  static Future<void> _handleNavigation(Map<String, dynamic> data) async {
    final type = data['type'];
    print("🔔 NOTIF TYPE: $type");

    // Pastikan Home & Controller hidup
    if (!Get.isRegistered<DepoController>()) {
      Get.offAllNamed(Routes.HOME);
      await Future.delayed(const Duration(milliseconds: 400));
    }

    final depo = Get.find<DepoController>();

    if (type == 'order') {
      depo.currentIndex.value = 1; // Orders
    } else if (type == 'profile') {
      depo.currentIndex.value = 3; // Profile
    } else {
      depo.currentIndex.value = 0; // Home
    }
  }
}
