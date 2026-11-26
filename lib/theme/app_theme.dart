import 'package:flutter/material.dart';

abstract final class AppColors {
  static const navy = Color(0xFF021254);
  static const page = Color(0xFFFCF8FF);
  static const paleGreen = Color(0xFFE8F5E9);
  static const paleGray = Color(0xFFF3F3F5);
  static const success = Color(0xFF43B34A);
  static const danger = Color(0xFFF44336);
}

abstract final class AppTheme {
  static final light = ThemeData(
    useMaterial3: false,
    primaryColor: AppColors.navy,
    scaffoldBackgroundColor: AppColors.page,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.navy,
      brightness: Brightness.light,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w500,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFF9E9E9E)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.navy, width: 1.5),
      ),
    ),
  );
}
