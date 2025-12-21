import 'package:get/get.dart';

// Pastikan import ini sesuai dengan lokasi file screen di folder project Anda
import '../../screens/home/home_screen.dart';
import '../../screens/login/login_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/orders/order_screen.dart';
import '../../screens/profile/profile_home_screen.dart';

class Routes {
  static const LOGIN = '/login';
  static const HOME = '/home';
  static const PROFILE = '/profile';
  static const ORDER = '/order';

  // 👇 TAMBAHAN: Route yang dipanggil oleh NotificationService
  static const KATALOG = '/katalog';
  static const TRACKING = '/tracking';
}

class AppPages {
  static final pages = [
    // Route Utama
    GetPage(name: Routes.LOGIN, page: () => const LoginScreen()),
    GetPage(name: Routes.HOME, page: () => const HomeScreen()),
    GetPage(name: Routes.PROFILE, page: () => const ProfileHomeScreen()),
    GetPage(name: Routes.ORDER, page: () => const OrderScreen()),

    // 👇 MAPPING ROUTE NOTIFIKASI
    // Saat notifikasi 'promo' diklik (/katalog), buka HomeScreen
    GetPage(name: Routes.KATALOG, page: () => const HomeScreen()),

    // Saat notifikasi 'tracking' diklik (/tracking), buka OrderScreen
    GetPage(name: Routes.TRACKING, page: () => const OrderScreen()),
  ];
}
