import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:twins_store/core/utils/theme/app_icon.dart';
import 'package:twins_store/modules/auth/controllers/cart_controller.dart';
import 'package:twins_store/modules/auth/models/product.dart';

import '../modules/auth/controllers/productcontroller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // الحصول على نسخة من الـ Controllers
    final CartController cartController = Get.find<CartController>();
    final ProductController productController = Get.find<ProductController>();

    return Scaffold(
      body: Obx(() {
        if (productController.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        if (productController.filteredProducts.isEmpty) {
          return Center(
            child: Text(
              'لا توجد منتجات متاحة',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(16.0),
          itemCount: productController.filteredProducts.length,
          itemBuilder: (context, index) {
            final product = productController.filteredProducts[index];
            return ProductCard(
              product: product,
              onAddToCart: () {
                cartController.addToCart(product);
              },
            );
          },
        );
      }),
    );
  }
}

// TODO: هذه الأداة (Widget) تمثل شكل المنتج الواحد
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onAddToCart;

  ProductCard({
    required this.product,
    required this.onAddToCart,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2.0,
      margin: EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // صورة المنتج
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: product.imageUrl.isNotEmpty
                  ? Image.asset(
                product.imageUrl,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 80,
                    height: 80,
                    color: Colors.grey[300],
                    child: Icon(Icons.image, color: Colors.grey[500]),
                  );
                },
              )
                  : Container(
                width: 80,
                height: 80,
                color: Colors.grey[300],
                child: Icon(Icons.image, color: Colors.grey[500]),
              ),
            ),
            SizedBox(width: 16.0),
            // تفاصيل المنتج (الاسم، الوصف، السعر)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18.0,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.0),
                  Text(
                    product.description,
                    style: TextStyle(color: Colors.grey[600]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8.0),
                  Text(
                    '${product.price.toStringAsFixed(2)} \$',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontSize: 16.0,
                    ),
                  ),
                ],
              ),
            ),
            // أيقونة السلة
            IconButton(
              icon: SvgPicture.asset(
                AppIcons.cart,
                width: 25,
                height: 25,
              ),
              onPressed: onAddToCart,
            ),
          ],
        ),
      ),
    );
  }
}