import 'package:flutter/material.dart';
import 'package:twins_store/main.dart';
import '../modules/auth/views/edit_profile_view.dart';
import '../modules/auth/views/signin.dart';
import '../modules/auth/views/splash_screen.dart';
import '../modules/auth/views/login.dart';
import '../pages/addprodect.dart';
import '../pages/cart_page.dart';
import '../pages/delete_product.dart';
import '../pages/edit_product.dart';
import '../pages/home_page.dart';
import 'package:get/get.dart';
import 'package:twins_store/modules/auth/controllers/registration.dart';

import '../pages/product_list_view.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register'; // إضافة مسار التسجيل
  static const String home = '/home';
  static const String main = '/main';
  static const String editProfile = '/edit-profile';
  static const String sign = '/sign';
  static const String productsList = '/products-list';
  static const String editProduct = '/edit-product';
  static const String deleteProduct = '/delete-product';
  static const String addProduct = '/add-product';
  static const String cart = '/cart';
  static const String home_page='/home_page';// إضافة مسار السلة

  static final routes = <String, WidgetBuilder>{
    splash: (BuildContext context) => const SplashScreen(),
    login: (BuildContext context) => const LoginView(),
    register: (BuildContext context) => const Signin(), // استخدام Signin للتسجيل
    home: (BuildContext context) => const MainScreen(),
    editProfile: (BuildContext context) => EditProfileView(),
    sign: (BuildContext context) => Signin(),
    productsList: (context) {
      final arguments = ModalRoute.of(context)!.settings.arguments;
      return ProductsListView(mode: arguments?.toString() ?? 'view');
    },
    editProduct: (context) => EditProductView(),
    deleteProduct: (context) => DeleteProductView(),
    addProduct: (BuildContext context) => AddProductView(),
    cart: (BuildContext context) => const CartPage(),
    home_page:(BuildContext context)=>const HomePage()// إضافة صفحة السلة
  };


}