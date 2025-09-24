import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:twins_store/core/utils/theme/app_color.dart';
import 'package:twins_store/core/utils/theme/app_icon.dart';
import 'package:twins_store/core/utils/theme/themes.dart';
import 'package:twins_store/modules/auth/controllers/navigation.dart';
import 'package:twins_store/modules/auth/views/login.dart';
import 'package:twins_store/routes/app_routes.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:twins_store/pages/account_page.dart';
import 'package:twins_store/pages/cart_page.dart';
import 'package:twins_store/pages/home_page.dart';
import 'package:twins_store/modules/auth/controllers/registration.dart';
// استيراد الـ Controllers
import 'core/services/database.dart';
import 'modules/auth/controllers/User_cntrolles.dart';
import 'modules/auth/controllers/cart_controller.dart';
import 'modules/auth/controllers/productcontroller.dart';

void main() async {
  // تهيئة قاعدة البيانات قبل تشغيل التطبيق
  WidgetsFlutterBinding.ensureInitialized();
  final DatabaseHelper dbHelper = DatabaseHelper();
  await dbHelper.database; // هذا سينشئ الجداول إذا لم تكن موجودة

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      initialBinding: BindingsBuilder(() {
        // وضع جميع الـ Controllers مرة واحدة هنا
        Get.put(NavigationController());
        Get.put(RegistrationController());
        Get.put(UserController());
        Get.put(ProductController());
        Get.put(CartController());
      }),
      debugShowCheckedModeBanner: false,
      title: 'Twins Store',
      theme: ThemeData(
          primarySwatch: Colors.deepPurple,
          fontFamily: "font1"
      ),
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: [
        Locale('ar', ''),
        Locale('en', ''),
      ],
      locale: Locale('ar', ''),
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
    );
  }
}


class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // الحصول على نسخة من الـ Controllers (تم تهيئتها مسبقاً)
    final NavigationController navigationController = Get.find<NavigationController>();
    final CartController cartController = Get.find<CartController>();

    // قائمة الصفحات التي سيتم عرضها في الجسم (body)
    final List<Widget> pages = [
      const HomePage(),
      const CartPage(),
      AccountPage(),
    ];

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60.0),
        child: AppBar(
          backgroundColor: AppColors.primaryLight,
          leading: IconButton(
            icon: SvgPicture.asset(
              AppIcons.search,
              width: 25,
              height: 25,
            ),
            onPressed: () {
              // TODO: إضافة البحث
            },
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'Twins Store',
                style: TextStyle(color: Colors.black, fontSize: 18,fontFamily: 'font1'),
              ),
              SvgPicture.asset(
                AppIcons.logo,
                width: 35,
                height: 35,
              ),
              SizedBox(width: 48),
            ],
          ),
          centerTitle: true,
          elevation: 0,
        ),
      ),
      body: Obx(() => pages[navigationController.currentIndex]),
      bottomNavigationBar: Obx(
            () => BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: navigationController.currentIndex,
          onTap: (index) {
            navigationController.changePage(index);
          },
          backgroundColor: AppColors.primaryLight,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.gray,
          selectedLabelStyle: TextStyle(fontSize: 0),
          unselectedLabelStyle: TextStyle(fontSize: 0),
          items: [
            BottomNavigationBarItem(
              icon: Transform.scale(
                scale: navigationController.currentIndex == 0 ? 1.2 : 1.0,
                child: SvgPicture.asset(AppIcons.homes, width: 24, height: 24),
              ),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Stack(
                children: [
                  Transform.scale(
                    scale: navigationController.currentIndex == 1 ? 1.2 : 1.0,
                    child: SvgPicture.asset(AppIcons.cart, width: 24, height: 24),
                  ),
                  Obx(() => cartController.itemCount > 0
                      ? Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        cartController.itemCount.toString(),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                      : SizedBox.shrink()),
                ],
              ),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Transform.scale(
                scale: navigationController.currentIndex == 2 ? 1.2 : 1.0,
                child: SvgPicture.asset(AppIcons.account, width: 24, height: 24),
              ),
              label: '',
            ),
          ],
        ),
      ),
    );
  }
}
