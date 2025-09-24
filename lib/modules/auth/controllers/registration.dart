import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:twins_store/modules/auth/controllers/User_cntrolles.dart';
import '../../../routes/app_routes.dart';
import 'package:twins_store/core/utils/theme/app_color.dart';

// TODO: هذا هو الـ Controller الجديد لإدارة التسجيل
// يمكنك وضعه في مسار منفصل مثل: 'lib/modules/auth/controllers/registration_controller.dart'
class RegistrationController extends GetxController {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxString username = ''.obs; // إضافة متغير لتخزين اسم المستخدم

  @override
  void onClose() {
    // التخلص من المتحكمات عند إغلاق الـ Controller
    firstNameController.dispose();
    lastNameController.dispose();
    titleController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  void validateAndNavigate() async {
    // التحقق من أن جميع الحقول ليست فارغة
    if (firstNameController.text.isEmpty ||
        lastNameController.text.isEmpty ||
        titleController.text.isEmpty ||
        phoneController.text.isEmpty ||
        passwordController.text.isEmpty) {
      Get.snackbar(
        "خطأ",
        "الرجاء تعبئة جميع الحقول المطلوبة.",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // التحقق من تطابق كلمتي المرور
    if (passwordController.text != confirmPasswordController.text) {
      // إذا كانت غير متطابقة، أظهر رسالة خطأ
      Get.snackbar(
        "خطأ",
        "كلمة المرور غير متطابقة.",
        snackPosition: SnackPosition.BOTTOM,
        colorText: AppColors.primary,
      );
      return;
    }

    // إذا كانت متطابقة، قم بإجراء عملية التسجيل
    isLoading.value = true;
    username.value = "${firstNameController.text} ";
    final UserController userController = Get.find<UserController>();

    // استخدام الدالة الجديدة التي تحفظ في قاعدة البيانات
    final success = await userController.setUserData(
      "${firstNameController.text} ${lastNameController.text}",
      titleController.text, // استخدام titleController كبريد إلكتروني
      passwordController.text,
      userPhone: phoneController.text,
    );

    isLoading.value = false;

    if (success) {
      // إذا نجح التسجيل، انتقل إلى الصفحة الرئيسية
      Get.offAllNamed(AppRoutes.home);
      Get.snackbar(
        "نجاح",
        "تم إنشاء الحساب بنجاح",
        snackPosition: SnackPosition.BOTTOM,
        colorText: AppColors.primary,
      );
    } else {
      // إذا فشل التسجيل، أظهر رسالة خطأ
      Get.snackbar(
        "خطأ",
        "حدث خطأ أثناء التسجيل. قد يكون البريد الإلكتروني مستخدمًا مسبقًا.",
        snackPosition: SnackPosition.BOTTOM,
        colorText: AppColors.primary
      );
    }
  }

  // دالة إضافية للتحقق من صحة البريد الإلكتروني
  bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  // دالة للتحقق من صحة رقم الهاتف
  bool isValidPhone(String phone) {
    final phoneRegex = RegExp(r'\d{9}$');
    return phoneRegex.hasMatch(phone);
  }

  // دالة للتحقق من قوة كلمة المرور
  bool isStrongPassword(String password) {
    return password.length >= 4;
  }
}