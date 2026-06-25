import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF1F2F63);
  static const Color secondary = Color(0xFF2C8DFF);
  static const Color accent = Color(0xFFEF4C4F);
  static const Color success = Color(0xFF32B45E);
  static const Color canvas = Color(0xFFF8F7FC);
  static const Color muted = Color(0xFF8E8E97);
  static const Color border = Color(0xFF1B2B59);

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: secondary,
        error: accent,
        surface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      fontFamily: 'Roboto',
    );
  }
}
