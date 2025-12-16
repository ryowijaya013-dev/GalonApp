import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('🌙 Background Message: ${message.messageId}');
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

// Ensure auto initialization is enabled which helps token generation
    await _fcm.setAutoInitEnabled(true);
    print('✅ FCM auto initialization enabled.');

    // Debug Firebase apps and platform to help diagnose token issues
    try {
      print(
          '🔍 Firebase apps: ${Firebase.apps.map((e) => e.options.projectId).toList()}');
    } catch (e) {
      print('⚠️ Unable to read Firebase apps: $e');
    }
    print('🖥️ Platform: ${kIsWeb ? "web" : defaultTargetPlatform}');

    // Try fetching token with retries in case Google Play Services or initialization is delayed
    Future<String?> _getTokenWithRetries({int attempts = 5}) async {
      for (int i = 0; i < attempts; i++) {
        try {
          final t = await _fcm.getToken();
          print('Attempt #${i + 1} getToken: $t');
          if (t != null && t.isNotEmpty) return t;
        } catch (e, st) {
          print('Error getting token (attempt ${i + 1}): $e\n$st');
        }
        await Future.delayed(const Duration(seconds: 2));
      }
      return null;
    }

    String? token = await _getTokenWithRetries();
    if (token == null) {
      print(
          '❌ FCM token unavailable after retries. Possible causes: emulator without Google Play services, missing/incorrect google-services.json, network issues, or Firebase project misconfiguration.');
    } else {
      print('🔥 FCM Token: $token');
    }

    // 3. Listener Token Refresh (Opsional)
    _fcm.onTokenRefresh.listen((newToken) {
      print('🔥 FCM Token Refreshed: $newToken');
    });

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Setup Init Local
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();

    await _local.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (details) {
        if (details.payload != null) {
          _handleNavigation(jsonDecode(details.payload!));
        }
      },
    );

    // Create Channel (with fallback if custom sound resource missing)
    try {
      await _local
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_androidChannel);
    } catch (e) {
      print('⚠️ Failed to create channel with custom sound: $e');
      // Create fallback channel without specifying custom sound to avoid crashes
      final fallbackChannel = AndroidNotificationChannel(
        _androidChannel.id,
        _androidChannel.name,
        description: _androidChannel.description,
        importance: _androidChannel.importance,
        playSound: true,
      );
      await _local
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(fallbackChannel);
    }

    // Foreground Handler
    FirebaseMessaging.onMessage.listen((RemoteMessage msg) async {
      print('☀️ Foreground Message: ${msg.notification?.title}');

      RemoteNotification? notification = msg.notification;
      AndroidNotification? android = msg.notification?.android;

      String? title = notification?.title ?? msg.data['title'];
      String? body = notification?.body ?? msg.data['body'];

      if ((title != null && title.isNotEmpty) ||
          (body != null && body.isNotEmpty)) {
        print('🔔 Showing local notification (foreground). title=$title');
        try {
          await _local.show(
            msg.hashCode,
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
                sound: const RawResourceAndroidNotificationSound('glug_glug'),
              ),
            ),
            payload: jsonEncode(msg.data),
          );
        } catch (e) {
          print('⚠️ Failed to show with custom sound: $e');
          print('🔁 Retrying notification without custom sound');
          try {
            await _local.show(
              msg.hashCode,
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
                ),
              ),
              payload: jsonEncode(msg.data),
            );
          } catch (e2) {
            print(
                '❌ Failed to show notification even without custom sound: $e2');
          }
        }
      } else {
        print(
            '⚠️ No title/body found in message; skipping local notification. data=${msg.data}');
      }
    });

    // Background Opened Handler
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage msg) {
      print('🚀 Background Notification Clicked');
      _handleNavigation(msg.data);
    });

    // Terminated Handler
    final initialMsg = await _fcm.getInitialMessage();
    if (initialMsg != null) {
      print('💀 Terminated Notification Clicked');
      Future.delayed(const Duration(seconds: 1), () {
        _handleNavigation(initialMsg.data);
      });
    }
  }

  static void _handleNavigation(Map<String, dynamic> data) {
    String type = data['type'] ?? '';

    print("Navigasi ke tipe: $type");

    if (type == 'promo') {
      Get.toNamed('/katalog', arguments: data['id']);
    } else if (type == 'tracking') {
      Get.toNamed('/tracking', arguments: data['id']);
    } else {
      Get.offAllNamed('/home');
    }
  }
}
