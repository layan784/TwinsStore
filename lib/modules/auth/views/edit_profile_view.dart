import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:twins_store/core/utils/tools/tools.dart';
import '../../../core/utils/theme/app_color.dart';
import '../controllers/User_cntrolles.dart';

class EditProfileView extends StatelessWidget {
  final UserController userController = Get.find<UserController>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  final RxBool isLoading = false.obs;

  @override
  Widget build(BuildContext context) {
    // تعبئة الحقول ببيانات المستخدم الحالية
    nameController.text = userController.username.value;
    phoneController.text = userController.phone.value;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primaryLight,
        title: CustomText(
          'تعديل الملف الشخصي',
          color: Colors.black,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: Colors.black),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
      ),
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
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // حقل الاسم
                    CustomTextField(
                      controller: nameController,
                      prefixIcon: Icons.person, hintText: 'الاسم *', onChanged: (value) {  },
                    ),
                    SizedBox(height: 20),

                    // حقل رقم الهاتف
                    CustomTextField(
                      controller: phoneController,
                     keyboard: TextInputType.phone,
                      prefixIcon: Icons.phone, hintText: 'رقم الهاتف', onChanged: (value) {  },
                    ),
                    SizedBox(height: 20),

                    // حقل كلمة السر الجديدة
                    CustomTextField(
                      controller: passwordController,
                      obscureText: true,
                      prefixIcon: Icons.lock, hintText: 'كلمة السر الجديدة (اختياري)', onChanged: (value) {  },
                    ),
                    SizedBox(height: 20),

                    // حقل تأكيد كلمة السر
                    if (passwordController.text.isNotEmpty)
                      CustomTextField(
                        controller: confirmPasswordController,
                        obscureText: true,
                        prefixIcon: Icons.lock_outline, hintText: 'تأكيد كلمة السر الجديدة', onChanged: (value) {  },
                      ),
                    if (passwordController.text.isNotEmpty) SizedBox(height: 20),

                    // زر الحفظ
                    Obx(() => isLoading.value
                        ? CircularProgressIndicator(color: AppColors.primary)
                        : CustomButton(
                      text: 'حفظ التغييرات',
                      onPressed: () => _updateProfile(),
                    ),
                    ),
                    SizedBox(height: 20),

                    // معلومات إضافية
                    Divider(color: Colors.grey[300]),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          CustomText(
                            'معلومات الحساب:',
                            color: Colors.grey[600],
                            fontWeight: FontWeight.bold,
                          ),
                          SizedBox(height: 8),
                          CustomText(
                            'البريد الإلكتروني: ${userController.email.value}',
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                          SizedBox(height: 4),
                          CustomText(
                            'حالة الحساب: ${userController.isLoggedIn.value ? "مفعل" : "غير مفعل"}',
                            color: userController.isLoggedIn.value ? Colors.green : Colors.orange,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // دالة لتحديث الملف الشخصي
  Future<void> _updateProfile() async {
    // التحقق من صحة البيانات
    if (nameController.text.isEmpty) {
      Get.snackbar(
        'خطأ',
        'يرجى إدخال الاسم',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // التحقق من تطابق كلمات السر إذا تم إدخال كلمة سر جديدة
    if (passwordController.text.isNotEmpty &&
        passwordController.text != confirmPasswordController.text) {
      Get.snackbar(
        'خطأ',
        'كلمات السر غير متطابقة',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;

    try {
      // تحديث رقم الهاتف إذا تم تغييره
      if (phoneController.text != userController.phone.value) {
        await userController.updatePhone(phoneController.text);
      }

      // تحديث كلمة السر إذا تم إدخال كلمة سر جديدة
      if (passwordController.text.isNotEmpty) {
        await userController.updatePassword(passwordController.text);
      }

      // تحديث الاسم في الـ Controller
      userController.username.value = nameController.text;

      Get.back();
      Get.snackbar(
        'نجاح',
        'تم تحديث البيانات بنجاح',
        snackPosition: SnackPosition.BOTTOM,
        colorText: AppColors.primary,
        duration: Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'تعذر تحديث البيانات: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}