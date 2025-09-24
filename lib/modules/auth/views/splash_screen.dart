import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:twins_store/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:twins_store/core/utils/theme/app_color.dart';
import '../controllers/User_cntrolles.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final UserController userController = Get.find<UserController>();

    // استخدم Future.delayed مع وقت أطول
    Future.delayed(Duration(milliseconds: 2500), () async {
      FlutterNativeSplash.remove();

      // انتظر أكثر لضمان اكتمال تحميل البيانات
      await Future.delayed(Duration(milliseconds: 1000));

      print('📊 التحقق النهائي:');
      print('- isLoggedIn: ${userController.isLoggedIn.value}');
      print('- userId: ${userController.userId.value}');
      print('- username: ${userController.username.value}');

      // تحقق إذا كانت البيانات محملة بشكل صحيح
      if (userController.isLoggedIn.value &&
          userController.userId.value > 0 &&
          userController.username.value != 'ضيف') {
        print('✅ تم تسجيل الدخول تلقائياً - الانتقال إلى Home');
        Get.offAllNamed(AppRoutes.home);
      } else {
        print('🔐 يحتاج تسجيل دخول - الانتقال إلى Login');
        Get.offAllNamed(AppRoutes.login);
      }
    });

    return Scaffold(
      backgroundColor: AppColors.primaryLight,
      body: Center(
        child: Image.asset('assets/logo/logo.png'),
      ),
    );
  }
}