// modules/product/views/products_list_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:twins_store/core/utils/theme/app_color.dart';
import 'package:twins_store/core/utils/tools/tools.dart'; // تأكد من استيراد الأدوات
import 'package:twins_store/pages/edit_product.dart';
import '../modules/auth/controllers/productcontroller.dart';
import '../modules/auth/models/product.dart';

class ProductsListView extends StatelessWidget {
  final String mode; // 'edit' أو 'delete'
  final ProductController productController = Get.find<ProductController>();

  ProductsListView({required this.mode});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryLight,
        title: CustomText(
          mode == 'edit' ? 'تعديل المنتجات' : 'حذف المنتجات',
          color: Colors.black,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: Colors.black),
        actions: [
          if (mode == 'edit' || mode == 'delete')
            IconButton(
              icon: Icon(Icons.search, color: Colors.black),
              onPressed: () => _showSearchDialog(),
            ),
        ],
      ),
      body: Container(
        color: AppColors.white,
        child: Obx(() {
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
                    mode == 'edit'
                        ? 'قم بإضافة منتجات لتظهر هنا'
                        : 'لا توجد منتجات متاحة للحذف',
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: productController.filteredProducts.length,
            itemBuilder: (context, index) {
              final product = productController.filteredProducts[index];
              return _buildProductItem(product);
            },
          );
        }),
      ),
    );
  }

  Widget _buildProductItem(Product product) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryLight,
          child: Icon(
            mode == 'edit' ? Icons.edit : Icons.delete,
            color: mode == 'edit' ? AppColors.primary : Colors.red,
          ),
        ),
        title: CustomText(
          product.name,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              'السعر: ${product.price.toStringAsFixed(2)} ريال',
              fontSize: 14,
              color: Colors.grey[700],
            ),
            SizedBox(height: 4),
            CustomText(
              product.description.length > 50
                  ? '${product.description.substring(0, 50)}...'
                  : product.description,
              fontSize: 12,
              color: Colors.grey[600],
            ),

          ],
        ),
        trailing: Icon(
          mode == 'edit' ? Icons.arrow_forward_ios : Icons.delete,
          color: mode == 'edit' ? AppColors.primary : Colors.red,
          size: 16,
        ),
        onTap: () {
          if (mode == 'edit') {
            productController.loadProductForEditing(product.id);
            Get.to(() => EditProductView());
          } else {
            ProductController.showDeleteConfirmation(product.id, product.name);
          }
        },
      ),
    );
  }

  void _showSearchDialog() {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomText(
                'بحث عن منتج',
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              SizedBox(height: 16),
              TextField(
                controller: productController.searchController,
                decoration: InputDecoration(
                  hintText: 'ابحث باسم أو وصف المنتج',
                  prefixIcon: Icon(Icons.search, color: AppColors.primary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onChanged: (value) => productController.filterProducts(),
              ),
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  CustomButton(
                    text: 'إلغاء',
                    onPressed: () => Get.back(),
                    color: Colors.grey[300],
                    textColor: Colors.black,
                  ),
                  CustomButton(
                    text: 'مسح',
                    onPressed: () {
                      productController.searchController.clear();
                      productController.filterProducts();
                      Get.back();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}