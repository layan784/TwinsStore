import 'package:get/get.dart';
import 'package:twins_store/pages/home_page.dart';
import 'package:twins_store/pages/cart_page.dart';
import 'package:twins_store/pages/account_page.dart';
import 'package:twins_store/modules/auth/views/splash_screen.dart';
import 'package:twins_store/modules/auth/views/login.dart';
import 'package:twins_store/main.dart';
import 'app_routes.dart';

// هذا الملف يجمع كل المسارات والصفحات في مكان واحد.
class AppPages {
  // هنا يتم تعريف كل صفحة بمسار (name) ودالة تبنيها (page).
  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const MainScreen(),
    ),
  ];
}