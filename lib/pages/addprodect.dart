// pages/addprodect.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:twins_store/core/utils/theme/app_color.dart';
import 'package:twins_store/core/utils/tools/tools.dart';

import '../modules/auth/controllers/productcontroller.dart';

class AddProductView extends StatelessWidget {
  final ProductController productController = Get.find<ProductController>();
  final TextEditingController categoryController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryLight,
        title: CustomText(
          'إضافة منتج جديد',
          color: Colors.black,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: Colors.black),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            productController.clearForm();
            Get.back();
          },
        ),
      ),
      body: Container(
        color: AppColors.white,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // عنوان الصفحة
                Center(
                  child: CustomText(
                    'أضف منتجك الجديد',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: 20),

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
                  hintText: 'سعر المنتج *',
                  keyboard: TextInputType.numberWithOptions(decimal: true),
                  prefixIcon: Icons.attach_money,
                  suffixText: 'ريال', onChanged: (value) {  },
                ),
                SizedBox(height: 20),


                // حقل وصف المنتج
                TextField(
                  controller: productController.productDescriptionController,
                  decoration: InputDecoration(
                    hintText: 'وصف المنتج *',
                    filled: true,
                    fillColor: Colors.grey[50],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.primary),
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    prefixIcon: Icon(Icons.description, color: Colors.grey),
                  ),
                  maxLines: 4,
                ),
                SizedBox(height: 20),

                // قسم إضافة الصور
                CustomText(
                  'صور المنتج:',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                SizedBox(height: 10),

                Obx(() => productController.productImages.isEmpty
                    ? Container(
                  height: 100,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image, size: 30, color: Colors.grey),
                        SizedBox(height: 5),
                        CustomText(
                          'لا توجد صور',
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ),
                )
                    : Container(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: productController.productImages.length,
                    itemBuilder: (context, index) {
                      return Stack(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            margin: EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              image: DecorationImage(
                                image: FileImage(productController.productImages[index]),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 5,
                            right: 5,
                            child: CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.red,
                              child: IconButton(
                                icon: Icon(Icons.close, size: 12, color: Colors.white),
                                onPressed: () => productController.removeImage(index),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                ),
                SizedBox(height: 10),

                // أزرار إضافة الصور
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'من المعرض',
                        onPressed: () => productController.addImageFromGallery(),
                        color: AppColors.primaryLight,
                        textColor: Colors.black,

                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: CustomButton(
                        text: 'الكاميرا',
                        onPressed: () => productController.addImageFromCamera(),
                        color: AppColors.primaryLight,
                        textColor: Colors.black,

                      ),
                    ),
                  ],
                ),
                SizedBox(height: 30),

                // زر إضافة المنتج
                Obx(() => productController.isLoading.value
                    ? Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: AppColors.primary),
                      SizedBox(height: 10),
                      CustomText(
                        'جاري إضافة المنتج...',
                        color: Colors.grey[600],
                      ),
                    ],
                  ),
                )
                    : CustomButton(
                  text: 'إضافة المنتج',
                  onPressed: () => _addProduct(),
                  color: AppColors.primary,
                  textColor: Colors.white,

                ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // دالة لإضافة المنتج
  Future<void> _addProduct() async {
    // التحقق من صحة البيانات
    if (productController.productNameController.text.isEmpty) {
      Get.snackbar(
        'خطأ',
        'يرجى إدخال اسم المنتج',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (productController.productPriceController.text.isEmpty) {
      Get.snackbar(
        'خطأ',
        'يرجى إدخال سعر المنتج',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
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
      return;
    }

    if (productController.productDescriptionController.text.isEmpty) {
      Get.snackbar(
        'خطأ',
        'يرجى إدخال وصف المنتج',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // إضافة المنتج
    await productController.addProduct();

    // بعد الإضافة الناجحة، العودة إلى الصفحة الرئيسية
    Get.offAllNamed('/main');
  }
}