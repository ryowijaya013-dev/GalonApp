import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class LifecycleWrapper extends StatefulWidget {
  final Widget child;
  const LifecycleWrapper({Key? key, required this.child}) : super(key: key);

  @override
  State<LifecycleWrapper> createState() => _LifecycleWrapperState();
}

class _LifecycleWrapperState extends State<LifecycleWrapper>
    with WidgetsBindingObserver {
  AppLifecycleState? _lastState;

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
    _lastState = state;
    print('🔁 App lifecycle changed: $state');
  }

  Future<bool> _onWillPop() async {
    // Only intercept back button on Android. On web/iOS, follow normal behavior.
    if (kIsWeb) return true;
    if (!Platform.isAndroid) return true;

    final shouldExit = await Get.dialog<bool?>(
      AlertDialog(
        title: const Text('Keluar Aplikasi'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Keluar')),
        ],
      ),
      barrierDismissible: true,
    );

    if (shouldExit == true) {
      // Use SystemNavigator.pop to close the Android activity nicely
      SystemNavigator.pop();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: widget.child,
    );
  }
}
