import 'package:flutter/material.dart';
import 'package:twins_store/core/utils/theme/app_color.dart';
import 'package:flutter/material.dart';
import 'package:twins_store/core/utils/theme/app_color.dart'; // تأكد من استيراد ملف الألوان
import 'package:get/get.dart';

class AppThemes {
  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSwatch(
      primarySwatch: Colors.indigo,
      brightness: Brightness.light,
    ),

    // تنسيقات ال AppBar
    appBarTheme: const AppBarTheme(
      backgroundColor:Colors.deepPurple,
      titleTextStyle: TextStyle(
        fontSize: 30,
        color: Colors.black,
      ),
      // للأيقونات داخل ال AppBar
      iconTheme: IconThemeData(
        color: Colors.black,
      ),
    ),

    // تنسيقات النصوص
    textTheme: TextTheme(
      titleSmall: TextStyle(
        color: AppColors.primary, // تم تغيير اللون ليتماشى مع ملف الألوان
        fontSize: 50,
      ),
      headlineLarge: TextStyle(
        fontSize: 32.0,
        fontWeight: FontWeight.bold,
        color: AppColors.black,
      ),
      headlineMedium: TextStyle(
        fontSize: 24.0,
        fontWeight: FontWeight.bold,
        color: AppColors.black,
      ),
      bodyLarge: TextStyle(
        fontSize: 16.0,
        color: AppColors.white,
      ),
    ),

    // تنسيقات زر الإجراء العائم (Floating Action Button)
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.primaryLight,
      foregroundColor: Colors.black,
      splashColor: Colors.white,
    ),

    splashColor: Colors.deepPurple,

    // تنسيقات شريط التنقل السفلي (Bottom Navigation Bar)
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      selectedIconTheme: IconThemeData(
        color: Colors.black,
      ),
      backgroundColor: Colors.white,
    ),

    // تنسيقات الأيقونات بشكل عام في التطبيق
    iconTheme: IconThemeData(
      color: Colors.black,
    ),

    // الخط الافتراضي للتطبيق
    fontFamily: "font1",
  );

}