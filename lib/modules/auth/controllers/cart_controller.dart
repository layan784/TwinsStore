import 'package:get/get.dart';
import 'package:twins_store/core/utils/theme/app_color.dart';
import 'package:twins_store/modules/auth/controllers/User_cntrolles.dart';
import 'package:twins_store/modules/auth/models/product.dart';
import 'package:twins_store/pages/home_page.dart';

import '../../../core/services/database.dart';

class CartController extends GetxController {
  final cartItems = <Product>[].obs;
  final RxBool isLoading = false.obs;
  final DatabaseHelper _databaseHelper = DatabaseHelper(); // إضافة DatabaseHelper

  @override
  void onInit() {
    super.onInit();
    // تحميل عناصر السلة من قاعدة البيانات عند بدء التشغيل
    loadCartItems();
  }

  // تحميل عناصر السلة من قاعدة البيانات
  Future<void> loadCartItems() async {
    try {
      isLoading.value = true;
      final UserController userController = Get.find<UserController>();

      if (userController.isLoggedIn.value) {
        final cartItemsData = await _databaseHelper.query(
            'cart_items',
            where: 'user_id = ?',
            whereArgs: [userController.userId.value]
        );

        cartItems.clear();

        for (var item in cartItemsData) {
          // جلب بيانات المنتج من جدول المنتجات
          final productData = await _databaseHelper.query(
              'products',
              where: 'id = ?',
              whereArgs: [item['product_id']]
          );

          if (productData.isNotEmpty) {
            final product = Product(
              id: productData.first['id'].toString(),
              name: productData.first['name'],
              price: productData.first['price'].toDouble(),
              description: productData.first['description'] ?? '',
              imageUrl: productData.first['image_url'] ?? '',
              createdAt: DateTime.fromMillisecondsSinceEpoch(productData.first['created_at'] ?? 0),
            );

            // إضافة المنتج إلى السلة بالكمية المناسبة
            for (int i = 0; i < (item['quantity'] ?? 1); i++) {
              cartItems.add(product);
            }
          }
        }
      }
    } catch (e) {
      print('Error loading cart items: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // إضافة منتج إلى السلة وحفظه في قاعدة البيانات
  Future<void> addToCart(Product product) async {
    try {
      final UserController userController = Get.find<UserController>();

      if (userController.isLoggedIn.value) {
        // التحقق إذا كان المنتج موجود بالفعل في السلة
        final existingItem = await _databaseHelper.query(
            'cart_items',
            where: 'product_id = ? AND user_id = ?',
            whereArgs: [int.parse(product.id), userController.userId.value]
        );

        if (existingItem.isNotEmpty) {
          // تحديث الكمية إذا كان المنتج موجوداً
          await _databaseHelper.update(
              'cart_items',
              {'quantity': (existingItem.first['quantity'] ?? 0) + 1},
              where: 'product_id = ? AND user_id = ?',
              whereArgs: [int.parse(product.id), userController.userId.value]
          );
        } else {
          // إضافة منتج جديد إلى السلة
          await _databaseHelper.insert('cart_items', {
            'product_id': int.parse(product.id),
            'quantity': 1,
            'user_id': userController.userId.value,
          });
        }

        // إضافة المنتج إلى القائمة المحلية
        cartItems.add(product);

        Get.snackbar(
          "تم الإضافة إلى السلة",
          "${product.name} أضيف إلى سلة التسوق.",
          snackPosition: SnackPosition.BOTTOM,
          duration: Duration(seconds: 2),
        );
      } else {
        Get.snackbar(
          "خطأ",
          "يجب تسجيل الدخول أولاً لإضافة منتجات إلى السلة",
          snackPosition: SnackPosition.BOTTOM,
          duration: Duration(seconds: 3),
        );
      }
    } catch (e) {
      Get.snackbar(
        "خطأ",
        "تعذر إضافة المنتج إلى السلة: $e",
        snackPosition: SnackPosition.BOTTOM,
        duration: Duration(seconds: 3),
      );
    }
  }

  // إزالة منتج من السلة وحذفه من قاعدة البيانات
  Future<void> removeFromCart(Product product) async {
    try {
      final UserController userController = Get.find<UserController>();

      if (userController.isLoggedIn.value) {
        // البحث عن المنتج في السلة
        final index = cartItems.indexWhere((item) => item.id == product.id);
        if (index != -1) {
          // إزالة المنتج من القائمة المحلية
          cartItems.removeAt(index);

          // تحديث الكمية في قاعدة البيانات
          final existingItem = await _databaseHelper.query(
              'cart_items',
              where: 'product_id = ? AND user_id = ?',
              whereArgs: [int.parse(product.id), userController.userId.value]
          );

          if (existingItem.isNotEmpty) {
            final currentQuantity = existingItem.first['quantity'] ?? 1;
            if (currentQuantity > 1) {
              // تقليل الكمية إذا كانت أكثر من 1
              await _databaseHelper.update(
                  'cart_items',
                  {'quantity': currentQuantity - 1},
                  where: 'product_id = ? AND user_id = ?',
                  whereArgs: [int.parse(product.id), userController.userId.value]
              );
            } else {
              // حذف العنصر إذا كانت الكمية 1
              await _databaseHelper.delete(
                  'cart_items',
                  where: 'product_id = ? AND user_id = ?',
                  whereArgs: [int.parse(product.id), userController.userId.value]
              );
            }
          }
        }
      }
    } catch (e) {
      Get.snackbar(
        "خطأ",
        "تعذر إزالة المنتج من السلة: $e",
        snackPosition: SnackPosition.BOTTOM,
        duration: Duration(seconds: 3),
      );
    }
  }

  // حذف جميع عناصر السلة من قاعدة البيانات
  Future<void> clearCart() async {
    try {
      final UserController userController = Get.find<UserController>();

      if (userController.isLoggedIn.value) {
        await _databaseHelper.delete(
            'cart_items',
            where: 'user_id = ?',
            whereArgs: [userController.userId.value]
        );
      }

      cartItems.clear();
    } catch (e) {
      print('Error clearing cart: $e');
    }
  }

  // حساب المجموع الكلي للسلة
  double get totalPrice {
    return cartItems.fold(0, (total, product) => total + product.price);
  }

  // الحصول على عدد العناصر في السلة
  int get itemCount {
    return cartItems.length;
  }

  // التحقق إذا كانت السلة فارغة
  bool get isEmpty {
    return cartItems.isEmpty;
  }

  // التحقق إذا كان المنتج موجوداً في السلة
  bool isProductInCart(Product product) {
    return cartItems.any((item) => item.id == product.id);
  }

  // الحصول على كمية منتج معين في السلة
  int getProductQuantity(Product product) {
    return cartItems.where((item) => item.id == product.id).length;
  }
}