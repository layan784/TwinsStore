import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:twins_store/core/utils/theme/app_color.dart';
import 'package:twins_store/modules/auth/controllers/cart_controller.dart';
import 'package:twins_store/pages/home_page.dart';
import 'package:twins_store/routes/app_routes.dart';

import '../modules/auth/models/product.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    // الوصول إلى نفس نسخة CartController
    final CartController cartController = Get.find<CartController>();

    return Scaffold(
      appBar: AppBar(
        title: Text('سلة التسوق'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(
                  () {
                if (cartController.isLoading.value) {
                  return Center(child: CircularProgressIndicator());
                }

                if (cartController.cartItems.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'سلة التسوق فارغة.',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'أضف بعض المنتجات لتظهر هنا',
                          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                        ),
                        // SizedBox(height: 20),
                        // ElevatedButton(
                        //   onPressed: () {
                        //     Get.offAllNamed(AppRoutes.);
                        //   },
                        //   child: Text('تسوق الآن'),
                        // ),
                      ],
                    ),
                  );
                } else {
                  return ListView.builder(
                    itemCount: cartController.cartItems.length,
                    itemBuilder: (context, index) {
                      final product = cartController.cartItems[index];
                      return ListTile(
                        leading: product.imageUrl.isNotEmpty
                            ? Image.asset(
                          product.imageUrl,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 50,
                              height: 50,
                              color: Colors.grey[300],
                              child: Icon(Icons.image, color: Colors.grey[500]),
                            );
                          },
                        )
                            : Container(
                          width: 50,
                          height: 50,
                          color: Colors.grey[300],
                          child: Icon(Icons.image, color: Colors.grey[500]),
                        ),
                        title: Text(product.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${product.price.toStringAsFixed(2)} \$'),
                            Text(
                              'الكمية: ${cartController.getProductQuantity(product)}',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.remove, color: Colors.orange),
                              onPressed: () {
                                cartController.removeFromCart(product);
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                // إزالة جميع كميات المنتج
                                _showRemoveAllDialog(context, cartController, product);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),
          // حاوية إجمالي الأسعار
          Obx(
                () {
              if (cartController.cartItems.isNotEmpty) {
                return Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Colors.grey.shade300)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 1,
                        blurRadius: 3,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'الإجمالي:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${cartController.totalPrice.toStringAsFixed(2)} \$',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.yallow,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'عدد العناصر:',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            '${cartController.itemCount} عنصر',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            // إضافة وظيفة الدفع هنا
                            _showCheckoutDialog(context, cartController);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'إتمام الشراء',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                return SizedBox.shrink();
              }
            },
          ),
        ],
      ),
    );
  }

  // دالة لعرض dialog تأكيد إزالة جميع كميات المنتج
  void _showRemoveAllDialog(BuildContext context, CartController cartController, Product product) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("حذف المنتج"),
          content: Text("هل تريد حذف جميع كميات '${product.name}' من السلة؟"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("إلغاء"),
            ),
            TextButton(
              onPressed: () {
                // حذف جميع كميات المنتج
                for (int i = 0; i < cartController.getProductQuantity(product); i++) {
                  cartController.removeFromCart(product);
                }
                Navigator.of(context).pop();
              },
              child: Text("حذف", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // دالة لعرض dialog تأكيد عملية الشراء
  void _showCheckoutDialog(BuildContext context, CartController cartController) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("إتمام الشراء"),
          content: Text("المبلغ الإجمالي: ${cartController.totalPrice.toStringAsFixed(2)} \$\n\nهل تريد إتمام عملية الشراء؟"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("إلغاء"),
            ),
            TextButton(
              onPressed: () {
                // محاكاة عملية الشراء
                cartController.clearCart();
                Navigator.of(context).pop();

                Get.snackbar(
                  'تمت العملية',
                  'تمت عملية الشراء بنجاح',
                  snackPosition: SnackPosition.BOTTOM,
                  duration: Duration(seconds: 3),
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );

                // العودة إلى الصفحة الرئيسية بعد ثانيتين
                Future.delayed(Duration(seconds: 2), () {
                  Get.offAllNamed(AppRoutes.home_page);
                });
              },
              child: Text("تأكيد", style: TextStyle(color: Colors.green)),
            ),
          ],
        );
      },
    );
  }
}