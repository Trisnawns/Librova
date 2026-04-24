import 'package:flutter/material.dart';

class AppTheme {
  // Warna
  static const Color primaryBlue = Color(0xFF4A7DA5);
  static const Color bgCream = Color(0xFFF8F5F0);
  static const Color darkText = Color(0xFF444444);
  static const Color lightText = Color(0xFF777777);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color activeDay = Color(0xFFA4B394);
  static const Color danger = Color(0xFFFF7675);
  
  // ✅ TAMBAHKAN INI:
  static const Color lightBlue = Color(0xFFE8F0F7);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: bgCream,
    primaryColor: primaryBlue,
    colorScheme: const ColorScheme.light(
      primary: primaryBlue,
      secondary: activeDay,
      surface: bgCream,
      error: danger,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryBlue,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: pureWhite,
        fontSize: 24,
        fontWeight: FontWeight.w800,
      ),
    ),
    cardTheme: const CardThemeData(
      color: pureWhite,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(25)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryBlue,
        foregroundColor: pureWhite,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: pureWhite,
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: Color(0xFFEEEEEE), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: primaryBlue, width: 2),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primaryBlue,
      elevation: 8,
    ),
  );
}