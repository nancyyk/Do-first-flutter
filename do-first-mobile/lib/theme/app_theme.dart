import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF6C5CE7);
  static const Color primaryLight = Color(0xFFA29BFE);
  static const Color primaryDark = Color(0xFF4C3DBF);
  static const Color accentGreen = Color(0xFF00B894);
  static const Color accentOrange = Color(0xFFFF7675);
  static const Color accentYellow = Color(0xFFFDCB6E);
  static const Color accentBlue = Color(0xFF74B9FF);
  static const Color danger = Color(0xFFFF4757);
  static const Color bgColor = Color(0xFFF8F7FF);
  static const Color cardColor = Colors.white;
  static const Color textColor = Color(0xFF2D3436);
  static const Color textMuted = Color(0xFF636E72);
  static const Color borderColor = Color(0xFFE8E6FF);
  static const Color highPriority = Color(0xFFFF4757);
  static const Color mediumPriority = Color(0xFFF39C12);
  static const Color lowPriority = Color(0xFF00B894);

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: bgColor,
        colorScheme: const ColorScheme.light(
          primary: primary,
          secondary: primaryLight,
          surface: cardColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: textColor),
          titleTextStyle: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
}