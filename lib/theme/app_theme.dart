import 'package:flutter/material.dart';

class AppColors {
  // Primary teal
  static const Color primary = Color(0xFF4BC8C8);
  static const Color primaryDark = Color(0xFF2AABAB);

  // Dark header/button color
  static const Color darkTeal = Color(0xFF1B3A52);

  // Background
  static const Color bgLight = Color(0xFFEFF5F7);
  static const Color bgWhite = Color(0xFFFFFFFF);

  // Text
  static const Color textDark = Color(0xFF1B2D3E);
  static const Color textGrey = Color(0xFF8A97A5);
  static const Color textLight = Color(0xFFFFFFFF);

  // Accent
  static const Color accent = Color(0xFF4BC8C8);
  static const Color dotActive = Color(0xFF4BC8C8);
  static const Color dotInactive = Color(0xFFCCDDE5);

  // Input
  static const Color inputBorder = Color(0xFFD8E6EC);
  static const Color inputBg = Color(0xFFF7FBFC);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    fontFamily: 'Poppins',
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
    scaffoldBackgroundColor: AppColors.bgLight,
    useMaterial3: true,
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.darkTeal,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 0,
        minimumSize: const Size(double.infinity, 52),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.inputBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      hintStyle: const TextStyle(color: AppColors.textGrey, fontSize: 14),
    ),
  );
}
