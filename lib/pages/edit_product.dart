// modules/product/views/edit_product_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:twins_store/core/utils/theme/app_color.dart';
import 'package:twins_store/core/utils/tools/tools.dart';
import '../modules/auth/controllers/productcontroller.dart';

class EditProductView extends StatelessWidget {
  final ProductController productController = Get.find<ProductController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryLight,
        title: CustomText(
          'تعديل المنتج',
          color: Colors.black,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: Colors.black),
        actions: [
          // زر لحذف المنتج
          IconButton(
            icon: Icon(Icons.delete, color: Colors.red),
            onPressed: () {
              if (productController.selectedProductId.value.isNotEmpty) {
                final product = productController.getProductById(productController.selectedProductId.value);
                ProductController.showDeleteConfirmation(product.id, product.name);
              }
            },
          ),
        ],
      ),
      body: Container(
        color: AppColors.black,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                // حقل اسم المنتج
                CustomTextField(
                  controller: productController.productNameController,
                  hintText: 'اسم المنتج *',
                  prefixIcon: Icons.shopping_bag, onChanged: (value) {  },
                ),
                SizedBox(height: 20),

                // حقل سعر المنتج
                CustomTextField(
                  controller: productController.productPriceController,
                  hintText: 'السعر *',
                  keyboard: TextInputType.numberWithOptions(decimal: true),
                  data: 'ريال',
                  prefixIcon: Icons.attach_money, onChanged: (value) {  },
                ),
                SizedBox(height: 20),

                // حقل وصف المنتج
                TextField(
                  controller: productController.productDescriptionController,
                  decoration: InputDecoration(
                    hintText: 'وصف المنتج *',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(40),
                      borderSide: BorderSide(color: AppColors.black),
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    prefixIcon: Icon(Icons.description, color: Colors.grey),
                  ),
                  maxLines: 4,
                ),
                SizedBox(height: 20),

                // حقل التصنيف (اختياري)
                CustomTextField(
                  hintText: 'التصنيف (اختياري)',
                  prefixIcon: Icons.category,
                  onChanged: (value) {
                    // يمكنك إضافة حقل التصنيف إلى الـ Controller إذا needed
                  },
                ),
                SizedBox(height: 30),

                // زر الحفظ مع مؤشر التحميل
                Obx(() => productController.isLoading.value
                    ? Column(
                  children: [
                    CircularProgressIndicator(color: AppColors.primary),
                    SizedBox(height: 10),
                    CustomText(
                      'جاري حفظ التغييرات...',
                      color: Colors.white,
                    ),
                  ],
                )
                    : Row(
                  children: [
                    // زر الحفظ
                    Expanded(
                      child: CustomButton(
                        text: 'حفظ التغييرات',
                        onPressed: () async {
                          if (_validateForm()) {
                            await productController.updateProduct();
                          }
                        },
                      ),
                    ),
                    SizedBox(width: 10),
                    // زر إلغاء
                    Expanded(
                      child: CustomButton(
                        text: 'إلغاء',
                        onPressed: () {
                          productController.clearForm();
                          Get.back();
                        },
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                ),

                // معلومات إضافية
                SizedBox(height: 20),
                Obx(() {
                  if (productController.selectedProductId.value.isNotEmpty) {
                    final product = productController.getProductById(productController.selectedProductId.value);
                    return Column(
                      children: [
                        Divider(color: Colors.white54),
                        CustomText(
                          'معلومات المنتج:',
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                        SizedBox(height: 8),
                        CustomText(
                          'رقم المنتج: ${product.id}',
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                        SizedBox(height: 4),
                        CustomText(
                          'تم الإنشاء: ${_formatDate(product.createdAt)}',
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ],
                    );
                  }
                  return SizedBox.shrink();
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // دالة للتحقق من صحة النموذج
  bool _validateForm() {
    if (productController.productNameController.text.isEmpty) {
      Get.snackbar(
        'خطأ',
        'يرجى إدخال اسم المنتج',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (productController.productPriceController.text.isEmpty) {
      Get.snackbar(
        'خطأ',
        'يرجى إدخال سعر المنتج',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    final price = double.tryParse(productController.productPriceController.text);
    if (price == null || price <= 0) {
      Get.snackbar(
        'خطأ',
        'يرجى إدخال سعر صحيح',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (productController.productDescriptionController.text.isEmpty) {
      Get.snackbar(
        'خطأ',
        'يرجى إدخال وصف المنتج',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    return true;
  }

  // دالة لتنسيق التاريخ
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}