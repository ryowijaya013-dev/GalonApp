import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/themes/app_theme.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/supabase_service.dart';
import 'data/services/galon_api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
    );
  }
}
