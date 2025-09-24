import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:twins_store/core/utils/theme/app_icon.dart';
import '../modules/auth/controllers/User_cntrolles.dart';
import '../modules/auth/controllers/productcontroller.dart';
import '../modules/auth/controllers/cart_controller.dart';
import '../routes/app_routes.dart';

class AccountPage extends StatelessWidget {
  final UserController userController = Get.find<UserController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // رأس الصفحة - معلومات المستخدم
            Obx(() => Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    // أيقونة الحساب
                    IconButton(
                      icon: SvgPicture.asset(
                        AppIcons.account,
                        width: 70,
                        height: 70,
                      ),
                      onPressed: () {},
                    ),
                    SizedBox(width: 16),
                    // معلومات المستخدم
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userController.username.value,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          if (userController.phone.value.isNotEmpty)
                            Text(
                              userController.phone.value,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          SizedBox(height: 4),
                          Text(
                            userController.isLoggedIn.value ? "حساب مفعل" : "زائر",
                            style: TextStyle(
                              fontSize: 12,
                              color: userController.isLoggedIn.value
                                  ? Colors.green
                                  : Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )),

            SizedBox(height: 20),

            // قائمة الخيارات
            Expanded(
              child: ListView(
                children: [
                  // زر تعديل الحساب
                  if (userController.isLoggedIn.value)
                    Card(
                      elevation: 1,
                      child: ListTile(
                        leading: Icon(Icons.edit, color: Colors.blue),
                        title: Text("تعديل الحساب"),
                        trailing: Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => Get.toNamed(AppRoutes.editProfile),
                      ),
                    ),

                  // زر إدارة المنتجات
                  if (userController.isLoggedIn.value)
                    Card(
                      elevation: 1,
                      child: ListTile(
                        leading: Icon(Icons.inventory, color: Colors.purple),
                        title: Text("إدارة المنتجات"),
                        trailing: Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => ProductController.showProductManagementSheet(),
                      ),
                    ),

                  // زر سلة التسوق
                  Card(
                    elevation: 1,
                    child: Obx(() {
                      final cartController = Get.find<CartController>();
                      return ListTile(
                        leading: Icon(Icons.shopping_cart, color: Colors.orange),
                        title: Text("سلة التسوق"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (cartController.itemCount > 0)
                              Container(
                                padding: EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  cartController.itemCount.toString(),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_ios, size: 16),
                          ],
                        ),
                        onTap: () => Get.toNamed(AppRoutes.cart),
                      );
                    }),
                  ),

                  // زر تسجيل الخروج
                  if (userController.isLoggedIn.value)
                    Card(
                      elevation: 1,
                      child: ListTile(
                        leading: Icon(Icons.logout, color: Colors.red),
                        title: Text("تسجيل الخروج"),
                        trailing: Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => _showLogoutConfirmation(),
                      ),
                    ),

                  // زر تسجيل الدخول (إذا كان المستخدم زائراً)
                  if (!userController.isLoggedIn.value)
                    Card(
                      elevation: 1,
                      child: ListTile(
                        leading: Icon(Icons.login, color: Colors.green),
                        title: Text("تسجيل الدخول / إنشاء حساب"),
                        trailing: Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => Get.toNamed(AppRoutes.login),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // دالة لعرض تأكيد تسجيل الخروج
  void _showLogoutConfirmation() {
    Get.defaultDialog(
      title: "تسجيل الخروج",
      middleText: "هل أنت متأكد من أنك تريد تسجيل الخروج؟",
      textConfirm: "نعم",
      textCancel: "إلغاء",
      confirmTextColor: Colors.white,
      onConfirm: () {
        // تنفيذ تسجيل الخروج
        final UserController userController = Get.find<UserController>();
        userController.logout();

        // تنظيف سلة التسوق
        final CartController cartController = Get.find<CartController>();
        cartController.clearCart();

        // العودة إلى صفحة تسجيل الدخول
        Get.offAllNamed(AppRoutes.login);
        Get.snackbar(
          "تم تسجيل الخروج",
          "تم تسجيل الخروج بنجاح",
          snackPosition: SnackPosition.BOTTOM,
          duration: Duration(seconds: 2),
        );
      },
    );
  }
}