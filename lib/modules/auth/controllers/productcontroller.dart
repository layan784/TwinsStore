import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:twins_store/routes/app_routes.dart';
import '../../../core/services/database.dart';
import '../../../core/utils/theme/app_color.dart';
import '../../../core/utils/tools/tools.dart';
import '../../../pages/addprodect.dart';
import '../../../pages/product_list_view.dart';
import '../models/product.dart';

class ProductController extends GetxController {
  // قوائم البيانات
  final RxList<Product> products = <Product>[].obs;
  final RxList<Product> filteredProducts = <Product>[].obs;

  // controllers للحقول
  final TextEditingController productNameController = TextEditingController();
  final TextEditingController productPriceController = TextEditingController();
  final TextEditingController productDescriptionController = TextEditingController();
  final TextEditingController searchController = TextEditingController();

  // متغيرات حالة
  final RxBool isLoading = false.obs;
  final RxList<File> productImages = <File>[].obs;
  final RxString selectedProductId = ''.obs;
  final ImagePicker _picker = ImagePicker();

  final DatabaseHelper _databaseHelper = DatabaseHelper(); // إضافة DatabaseHelper

  @override
  void onInit() {
    super.onInit();
    // تحميل المنتجات من قاعدة البيانات بدلاً من البيانات التجريبية
    loadProductsFromDatabase();
    // // تصفية المنتجات عند تغيير البحث أو الفئة
    // ever(searchController, (_) => filterProducts());
    // ever(selectedCategory, (_) => filterProducts());
  }

  @override
  void onClose() {
    productNameController.dispose();
    productPriceController.dispose();
    productDescriptionController.dispose();
    searchController.dispose();
    super.onClose();
  }

  // تحميل المنتجات من قاعدة البيانات
  Future<void> loadProductsFromDatabase() async {
    try {
      isLoading.value = true;
      final productsList = await _databaseHelper.query('products');

      products.clear();
      for (var productData in productsList) {
        products.add(Product(
          id: productData['id'].toString(),
          name: productData['name'],
          price: productData['price'].toDouble(),
          description: productData['description'] ?? '',
          imageUrl: productData['image_url'] ?? '',
          createdAt: DateTime.fromMillisecondsSinceEpoch(productData['created_at'] ?? 0),
        ));
      }

      filterProducts();
    } catch (e) {
      print('Error loading products from database: $e');
      // في حالة الخطأ، نستخدم البيانات التجريبية كبديل
      _initializeDemoProducts();
    } finally {
      isLoading.value = false;
    }
  }

  // تهيئة منتجات تجريبية (كبديل عند وجود خطأ)
  void _initializeDemoProducts() {
    products.addAll([
      Product(
        id: '1',
        name: 'هاتف Samsung Galaxy S23',
        price: 2999.0,
        description: 'هاتف ذكي بشاشة 6.1 بوصة وكاميرا 50 ميجابكسل',
        createdAt: DateTime.now(),
        imageUrl: '',
      ),
      Product(
        id: '2',
        name: 'لابتوب Dell XPS 13',
        price: 4500.0,
        description: 'لابتوب بشاشة 13.4 بوصة ومعالج Intel Core i7',
        createdAt: DateTime.now(),
        imageUrl: '',
      ),
      Product(
        id: '3',
        name: 'سماعات AirPods Pro',
        price: 999.0,
        description: 'سماعات لاسلكية مع عزل ضوضاء نشط',
        createdAt: DateTime.now(),
        imageUrl: '',
      ),
      Product(
        id: '4',
        name: 'تيشيرت قطني',
        price: 89.0,
        description: 'تيشيرت قطني مريح ومناسب لجميع الأوقات',
        createdAt: DateTime.now(),
        imageUrl: '',
      ),
    ]);
    filterProducts();
  }

  // تصفية المنتجات حسب البحث والفئة
  void filterProducts() {
    final searchText = searchController.text.toLowerCase();

    filteredProducts.value = products.where((product) {
      final matchesSearch = product.name.toLowerCase().contains(searchText) ||
          product.description.toLowerCase().contains(searchText);

      return matchesSearch;
    }).toList();
  }

  // إضافة صورة من المعرض
  Future<void> addImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        productImages.add(File(image.path));
      }
    } catch (e) {
      Get.snackbar('خطأ', 'تعذر اختيار الصورة',snackPosition: SnackPosition.BOTTOM,colorText: AppColors.primary);
    }
  }

  // إضافة صورة من الكاميرا
  Future<void> addImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        productImages.add(File(image.path));
      }
    } catch (e) {
      Get.snackbar('خطأ', 'تعذر التقاط صورة',snackPosition: SnackPosition.BOTTOM,colorText: AppColors.primary);
    }
  }

  // حذف صورة
  void removeImage(int index) {
    productImages.removeAt(index);
  }

  // إضافة منتج جديد إلى قاعدة البيانات
  Future<void> addProduct() async {
    if (productNameController.text.isEmpty ||
        productPriceController.text.isEmpty ||
        productDescriptionController.text.isEmpty) {
      Get.snackbar('خطأ', 'يرجى ملء جميع الحقول المطلوبة'
      ,snackPosition: SnackPosition.BOTTOM,colorText: AppColors.primary);
      return;
    }

    isLoading.value = true;

    try {
      // حفظ المنتج في قاعدة البيانات
      final productId = await _databaseHelper.insert('products', {
        'name': productNameController.text,
        'price': double.parse(productPriceController.text),
        'description': productDescriptionController.text,
        'category': '', // يمكنك إضافة حقل للتصنيف إذا needed
        'image_url': '', // يمكنك حفظ رابط الصورة هنا
        'created_at': DateTime.now().millisecondsSinceEpoch,
        'user_id': 1, // يمكنك تغيير هذا ليكون user_id المستخدم الحالي
      });

      if (productId > 0) {
        // إضافة المنتج إلى القائمة المحلية
        final newProduct = Product(
          id: productId.toString(),
          name: productNameController.text,
          price: double.parse(productPriceController.text),
          description: productDescriptionController.text,
          createdAt: DateTime.now(),
          imageUrl: '',
        );

        products.add(newProduct);
        filterProducts();

        Get.snackbar('نجاح', 'تم إضافة المنتج بنجاح',
          snackPosition: SnackPosition.BOTTOM,
        );

        clearForm();
        Get.back();
      } else {
        Get.snackbar('خطأ', 'تعذر إضافة المنتج إلى قاعدة البيانات');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'تعذر إضافة المنتج: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // تحميل بيانات المنتج للتعديل
  void loadProductForEditing(String productId) {
    final product = products.firstWhere((p) => p.id == productId);
    selectedProductId.value = productId;
    productNameController.text = product.name;
    productPriceController.text = product.price.toString();
    productDescriptionController.text = product.description;
  }

  // تحديث منتج موجود في قاعدة البيانات
  Future<void> updateProduct() async {
    if (productNameController.text.isEmpty ||
        productPriceController.text.isEmpty ||
        productDescriptionController.text.isEmpty) {
      Get.snackbar('خطأ', 'يرجى ملء جميع الحقول المطلوبة');
      return;
    }

    isLoading.value = true;

    try {
      // تحديث المنتج في قاعدة البيانات
      final updatedRows = await _databaseHelper.update(
        'products',
        {
          'name': productNameController.text,
          'price': double.parse(productPriceController.text),
          'description': productDescriptionController.text,
        },
        where: 'id = ?',
        whereArgs: [int.parse(selectedProductId.value)],
      );

      if (updatedRows > 0) {
        // تحديث المنتج في القائمة المحلية
        final index = products.indexWhere((p) => p.id == selectedProductId.value);
        if (index != -1) {
          final updatedProduct = Product(
            id: selectedProductId.value,
            name: productNameController.text,
            price: double.parse(productPriceController.text),
            description: productDescriptionController.text,
            createdAt: products[index].createdAt,
            imageUrl: products[index].imageUrl,
          );

          products[index] = updatedProduct;
          filterProducts();

          Get.snackbar('نجاح', 'تم تحديث المنتج بنجاح',
            snackPosition: SnackPosition.BOTTOM,
          );

          clearForm();
          Get.back();
        }
      } else {
        Get.snackbar('خطأ', 'تعذر تحديث المنتج في قاعدة البيانات');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'تعذر تحديث المنتج: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // حذف منتج من قاعدة البيانات
  Future<void> deleteProduct(String productId) async {
    try {
      // حذف المنتج من قاعدة البيانات
      final deletedRows = await _databaseHelper.delete(
        'products',
        where: 'id = ?',
        whereArgs: [int.parse(productId)],
      );

      if (deletedRows > 0) {
        // حذف المنتج من القائمة المحلية
        products.removeWhere((p) => p.id == productId);
        filterProducts();

        Get.snackbar('نجاح', 'تم حذف المنتج بنجاح',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar('خطأ', 'تعذر حذف المنتج من قاعدة البيانات');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'تعذر حذف المنتج: $e');
    }
  }

  // الحصول على منتج بواسطة ID
  Product getProductById(String productId) {
    return products.firstWhere((p) => p.id == productId);
  }

  // مسح الحقول
  void clearForm() {
    productNameController.clear();
    productPriceController.clear();
    productDescriptionController.clear();
    productImages.clear();
    selectedProductId.value = '';
  }

  // فتح Bottom Sheet لإدارة المنتجات
  static void showProductManagementSheet() {
    final ProductController controller = Get.find<ProductController>();

    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              SizedBox(height: 20),

              CustomText(
                'إدارة المنتجات',
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              SizedBox(height: 20),

              // زر إضافة منتج
              _buildOptionButton(
                icon: Icons.add,
                title: 'إضافة منتج جديد',
                color: AppColors.primary,
                onTap: () {
                  Get.back();
                  controller.clearForm();
                  Get.to(() => AddProductView());
                },
              ),

              // زر تعديل منتج
              _buildOptionButton(
                icon: Icons.edit,
                title: 'تعديل منتج',
                color: AppColors.primary,
                onTap: () {
                  Get.back();
                  Get.to(() => ProductsListView(mode: 'edit'));
                },
              ),

              // زر حذف منتج
              _buildOptionButton(
                icon: Icons.delete,
                title: 'حذف منتج',
                color: Colors.red,
                onTap: () {
                  Get.back();
                  Get.to(() => ProductsListView(mode: 'delete'));
                },
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  static Widget _buildOptionButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required Color color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: CustomText(
        title,
        color: color,
        fontSize: 16,
      ),
      onTap: onTap,
    );
  }

  // تأكيد حذف المنتج
  static void showDeleteConfirmation(String productId, String productName) {
    Get.defaultDialog(
      title: "حذف المنتج",
      middleText: "هل أنت متأكد من أنك تريد حذف '$productName'؟",
      textConfirm: "نعم، احذف",
      textCancel: "إلغاء",
      confirmTextColor: Colors.white,
      onConfirm: () {
        final ProductController controller = Get.find<ProductController>();
        controller.deleteProduct(productId);
        Get.back();
      },
    );
  }
}