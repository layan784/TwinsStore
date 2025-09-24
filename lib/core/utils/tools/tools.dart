import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:twins_store/core/utils/theme/app_color.dart';
import 'package:twins_store/core/utils/theme/app_icon.dart';
import 'package:get/get.dart';

// 1. زر مخصص (Custom Button)
import 'package:flutter/material.dart';
import 'package:twins_store/core/utils/theme/app_color.dart';
import 'package:flutter_svg/flutter_svg.dart';

// 1. زر مخصص (Custom Button)
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? color;
  final Color? textColor;
  final double? width;

  const CustomButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.color,
    this.textColor,
    this.width,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor ?? AppColors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// 2. نص مخصص (Custom Text)
class CustomText extends StatelessWidget {
  final String text;
  final double fontSize;
  final FontWeight fontWeight;
  final Color? color;
  final TextOverflow? overflow;
final int? maxLines;
  const CustomText(
      this.text, {
        Key? key,
        this.fontSize = 14,
        this.fontWeight = FontWeight.normal,
        this.color,  this.overflow,
        this.maxLines,
      }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color ?? AppColors.black,
      ),
    );
  }
}

// 3. حقل إدخال نص مخصص (Custom TextField)
class CustomTextField extends StatelessWidget {
  final String hintText;
  final TextEditingController? controller;
  final bool obscureText;
  final String? icon;
  final String? data;
  final bool isPassword;
  final TextInputType? keyboard;
  final TextInputAction? action;
  final IconData? prefixIcon;
  final  Function(dynamic value) onChanged;
  final String? suffixText;

  const CustomTextField({
    Key? key,
    required this.hintText,
    this.controller,
    this.obscureText = false,
    this.icon,
    this.data,
    this.isPassword = false,
    this.keyboard,
    this.action,
    this.prefixIcon,
    required this.onChanged,
    this.suffixText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: isPassword, // هذا المتغير يتحكم في إخفاء النص
      decoration: InputDecoration(
        hintText: hintText,

        prefix: data != null
            ? Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: Text(
            data!,
            style: const TextStyle(
              color: Colors.black,
            ),
          ),
        )
            : null,
        prefixIcon: icon != null
            ? SvgPicture.asset(
          icon!,
          width: 24,
          height: 24,
          colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
        )
            : null,
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(40),
          borderSide: const BorderSide(
            color: AppColors.black,
          ),
        ),
      ),
      keyboardType: keyboard,
      textInputAction: action,
    );
  }
}