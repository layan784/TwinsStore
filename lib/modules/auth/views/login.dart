import 'package:flutter/material.dart';
import 'package:twins_store/core/utils/theme/app_color.dart';
import 'package:twins_store/core/utils/theme/app_icon.dart';
import 'package:twins_store/core/utils/tools/tools.dart';
import 'package:twins_store/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:twins_store/modules/auth/controllers/registration.dart';

class LoginView extends StatelessWidget {
  const LoginView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // الحصول على نسخة من الـ Controller
    final RegistrationController registrationController = Get.put(RegistrationController());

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
              child: SizedBox(
                height: MediaQuery.of(context).size.height,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomText(
                      "إنشاء حساب",
                      color: AppColors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 30,
                    ),
                    SizedBox(height: 30),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: registrationController.firstNameController,
                            hintText: "الاسم الأول", onChanged: (value) {  },
                          ),
                        ),
                        SizedBox(width: 15),
                        Expanded(
                          child: CustomTextField(
                            controller: registrationController.lastNameController,
                            hintText: "الاسم الثاني", onChanged: (value) {  },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 15),
                    CustomTextField(
                      controller: registrationController.titleController,
                      hintText: "البريد الالكتروني", onChanged: (value) {  },
                    ),
                    SizedBox(height: 15),
                    CustomTextField(
                      controller: registrationController.phoneController,
                      hintText: "ادخل رقم الهاتف",
                      data: "967+",
                      keyboard: TextInputType.phone, onChanged: (value) {  },
                    ),
                    SizedBox(height: 15),
                    CustomTextField(
                      controller: registrationController.passwordController,
                      hintText: "ادخل كلمة السر",
                      icon: AppIcons.key,
                      isPassword: true,
                      action: TextInputAction.done, onChanged: (value) {  },
                    ),
                    SizedBox(height: 15),
                    CustomTextField(
                      controller: registrationController.confirmPasswordController,
                      hintText: "تأكيد كلمة السر",
                      icon: AppIcons.key,
                      isPassword: true,
                      action: TextInputAction.done, onChanged: (value) {  },
                    ),
                    SizedBox(height: 30),
                    Obx(() {
                      if (registrationController.isLoading.value) {
                        return const CircularProgressIndicator();
                      } else {
                        return CustomButton(
                          text: "إنشاء حساب",
                          onPressed: registrationController.validateAndNavigate,
                        );
                      }
                    }),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
