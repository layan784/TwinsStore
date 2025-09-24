// modules/auth/controllers/login_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:twins_store/modules/auth/controllers/User_cntrolles.dart';
import 'package:twins_store/routes/app_routes.dart';

import '../../../core/utils/theme/app_color.dart';

class LoginController extends GetxController {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final RxBool isLoading = false.obs;

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> login() async {
    // التحقق من الحقول
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar(
        "خطأ",
        "الرجاء إدخال البريد الإلكتروني وكلمة السر",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isLoading.value = true;

    try {
      // استخدام الدالة الجديدة للتحقق من قاعدة البيانات
      final UserController userController = Get.find<UserController>();
      final loginSuccess = await userController.login(
        usernameController.text, // استخدام كبريد إلكتروني
        passwordController.text,
      );

      isLoading.value = false;

      if (loginSuccess) {
        // الحصول على المسار المستهدف من arguments إن وجد
        final Map<String, dynamic>? arguments = Get.arguments;
        final String redirectTo = arguments?['redirectTo'] ?? AppRoutes.home;
        Get.offAllNamed(redirectTo);
        Get.snackbar(
          "مرحباً ${userController.firstName}",
          "تم تسجيل الدخول بنجاح",
            snackPosition: SnackPosition.BOTTOM,colorText: AppColors.primary
         , duration: Duration(seconds: 2),
        );
      } else {
        Get.snackbar(
          "خطأ",
          "البريد الإلكتروني أو كلمة المرور غير صحيحة",
          snackPosition: SnackPosition.BOTTOM,
          duration: Duration(seconds: 3),
        );
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        "خطأ",
        "حدث خطأ أثناء تسجيل الدخول: $e",
        snackPosition: SnackPosition.BOTTOM,
        duration: Duration(seconds: 3),
      );
    }
  }

  // دالة للانتقال إلى صفحة التسجيل
  void navigateToRegister() {
    Get.toNamed(AppRoutes.cart);  }

  // دالة للانتقال إلى صفحة استعادة كلمة المرور (إذا كانت موجودة)
  void navigateToForgotPassword() {
    Get.snackbar(
      "معلومة",
      "سيتم إضافة هذه الميزة قريباً",
        snackPosition: SnackPosition.BOTTOM,colorText: AppColors.primary);
    // إذا كان لديك صفحة استعادة كلمة المرور، استخدم:
    // Get.toNamed(AppRoutes.forgotPassword);
  }

  // دالة للتحقق من صحة البريد الإلكتروني
  bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  // دالة للتحقق من قوة كلمة المرور
  bool isStrongPassword(String password) {
    return password.length >= 6;
  }
}