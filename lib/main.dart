import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'dart:io' show Platform;
import 'package:flutter/services.dart';

import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/themes/app_theme.dart';

import 'data/services/local_storage_service.dart';
import 'data/services/supabase_service.dart';
import 'data/services/galon_api_service.dart';
import 'data/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await NotificationService.init();

  await Get.putAsync(() => LocalStorageService().init());
  await Get.putAsync(() => SupabaseService().init());
  Get.put(GalonApiService());

  runApp(const DepoBancarApp());
}

class DepoBancarApp extends StatelessWidget {
  const DepoBancarApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Get.find<SupabaseService>();
    final isLoggedIn = authService.client.auth.currentUser != null;

    return GetMaterialApp(
      title: 'Depo Bancar',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialBinding: InitialBinding(),
      initialRoute: isLoggedIn ? Routes.HOME : Routes.LOGIN,
      getPages: AppPages.pages,
      // Wrap the app with a lifecycle and exit handler to intercept back presses
      builder: (context, child) =>
          LifecycleAndExitHandler(child: child ?? const SizedBox()),
    );
  }
}

class LifecycleAndExitHandler extends StatefulWidget {
  final Widget child;
  const LifecycleAndExitHandler({required this.child, Key? key})
      : super(key: key);

  @override
  State<LifecycleAndExitHandler> createState() =>
      _LifecycleAndExitHandlerState();
}

class _LifecycleAndExitHandlerState extends State<LifecycleAndExitHandler>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // You can handle lifecycle-specific tasks here
    // e.g., pause background audio, stop location tracking, etc.
    print('📱 App lifecycle changed: $state');
  }

  Future<bool> _onWillPop() async {
    // If navigator can pop a route, let it
    if (Navigator.of(context).canPop()) return true;

    // Otherwise ask the user before exiting the app
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(c).pop(false),
              child: const Text('Tidak')),
          TextButton(
              onPressed: () => Navigator.of(c).pop(true),
              child: const Text('Ya')),
        ],
      ),
    );

    if (shouldExit == true) {
      if (Platform.isAndroid) {
        SystemNavigator.pop();
        return false;
      }
      return true;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(onWillPop: _onWillPop, child: widget.child);
  }
}
