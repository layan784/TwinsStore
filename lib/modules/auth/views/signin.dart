// modules/auth/views/signin.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:twins_store/core/utils/theme/app_color.dart';
import 'package:twins_store/core/utils/theme/app_icon.dart';
import 'package:twins_store/core/utils/tools/tools.dart';
import 'package:twins_store/routes/app_routes.dart';
import 'package:twins_store/modules/auth/controllers/login_controlles.dart';

class Signin extends StatelessWidget {
  const Signin({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // استخدام LoginController بدلاً من RegistrationController
    final LoginController loginController = Get.put(LoginController());

    // الحصول على المسار المستهدف من arguments
    final Map<String, dynamic>? arguments = Get.arguments;
    final String redirectTo = arguments?['redirectTo'] ?? AppRoutes.home;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomText(
                    "تسجيل دخول",
                    color: AppColors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 30,
                  ),
                  SizedBox(height: 30),

                  // حقل اسم المستخدم
                  CustomTextField(
                    controller: loginController.usernameController,
                    hintText: "اسم المستخدم",
                    icon: AppIcons.account, onChanged: (value) {  },
                  ),

                  SizedBox(height: 15),

                  // حقل كلمة السر
                  CustomTextField(
                    controller: loginController.passwordController,
                    hintText: "كلمة السر",
                    icon: AppIcons.key,
                    isPassword: true,
                    action: TextInputAction.done, onChanged: (value) {  },
                  ),

                  SizedBox(height: 30),

                  // زر تسجيل الدخول
                  Obx(() {
                    if (loginController.isLoading.value) {
                      return const CircularProgressIndicator();
                    } else {
                      return CustomButton(
                        text: "تسجيل دخول",
                        onPressed: loginController.login,
                      );
                    }
                  }),

                  SizedBox(height: 20),

                  // رابط إنشاء حساب جديد

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}