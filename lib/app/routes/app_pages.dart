import 'package:get/get.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/login/login_screen.dart';

class Routes {
  static const LOGIN = '/login';
  static const HOME = '/home';
  // Bisa ditambah nanti: ORDERS, PROFILE, dll
}

class AppPages {
  static final pages = [
    GetPage(name: Routes.LOGIN, page: () => const LoginScreen()),
    GetPage(name: Routes.HOME, page: () => const HomeScreen()),
  ];
}
