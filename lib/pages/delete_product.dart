// modules/product/views/delete_product_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:twins_store/core/utils/theme/app_color.dart';
import 'package:twins_store/core/utils/tools/tools.dart';
import '../modules/auth/controllers/productcontroller.dart';
import '../modules/auth/models/product.dart';

class DeleteProductView extends StatelessWidget {
  final ProductController productController = Get.find<ProductController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryLight,
        title: CustomText(
          'حذف المنتجات',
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
      body: Obx(() {
        if (productController.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        if (productController.filteredProducts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                CustomText(
                  'لا توجد منتجات',
                  fontSize: 18,
                  color: Colors.grey,
                ),
                SizedBox(height: 8),
                CustomText(
                  'لا توجد منتجات متاحة للحذف',
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                SizedBox(height: 20),
                CustomButton(
                  text: 'العودة',
                  onPressed: () => Get.back(),
                  color: AppColors.primary,
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(16.0),
          itemCount: productController.filteredProducts.length,
          itemBuilder: (context, index) {
            final product = productController.filteredProducts[index];
            return _buildDeleteProductCard(product);
          },
        );
      }),
    );
  }

  Widget _buildDeleteProductCard(Product product) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      color: Colors.white,
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // اسم المنتج
            CustomText(
              product.name,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            SizedBox(height: 8),

            // سعر المنتج
            CustomText(
              'السعر: ${product.price.toStringAsFixed(2)} ريال',
              fontSize: 16,
              color: Colors.grey[700],
            ),
            SizedBox(height: 8),

            // وصف المنتج
            if (product.description.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    'الوصف:',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                  ),
                  SizedBox(height: 4),
                  CustomText(
                    product.description.length > 100
                        ? '${product.description.substring(0, 100)}...'
                        : product.description,
                    fontSize: 12,
                    color: Colors.grey[600],
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8),
                ],
              ),

            // معلومات إضافية
            Row(
              children: [
                CustomText(
                  'رقم المنتج: ',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
                CustomText(
                  product.id,
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ],
            ),
            SizedBox(height: 4),

            Row(
              children: [
                CustomText(
                  'تم الإنشاء: ',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
                CustomText(
                  _formatDate(product.createdAt),
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ],
            ),
            SizedBox(height: 16),

            // زر الحذف
            Center(
              child: CustomButton(
                text: 'حذف المنتج',
                onPressed: () => _showDeleteConfirmation(product),
                color: Colors.red,
                width: 200,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // دالة لعرض تأكيد الحذف
  void _showDeleteConfirmation(Product product) {
    Get.defaultDialog(
      title: "حذف المنتج",
      titleStyle: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
      middleText: "هل أنت متأكد من أنك تريد حذف '${product.name}'؟\n\nهذا الإجراء لا يمكن التراجع عنه.",
      textConfirm: "نعم، احذف",
      textCancel: "إلغاء",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      cancelTextColor: AppColors.primary,
      onConfirm: () async {
        Get.back();
        await productController.deleteProduct(product.id);

        // عرض رسالة نجاح
        Get.snackbar(
          "تم الحذف",
          "تم حذف المنتج '${product.name}' بنجاح",
          snackPosition: SnackPosition.BOTTOM,
          duration: Duration(seconds: 3),
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      },
      onCancel: () {
        // إلغاء العملية
      },
    );
  }

  // دالة لتنسيق التاريخ
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}