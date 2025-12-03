import 'package:flutter/material.dart';
import 'package:front_end/utils/theme/app_colors.dart';

class TTextTheme {
  TTextTheme._();

  static TextTheme lightTextTheme = const TextTheme(
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
    headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
    headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF111827)),

    titleLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF111827)),
    titleSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: Color(0xFF111827)),

    bodyLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF111827)),
    bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: Color(0xFF111827)),
    bodySmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF4B5563)),

    labelLarge: TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: Color(0xFF111827)), 
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: Color(0xFF4B5563)),
  );

  static TextTheme darkTextTheme = const TextTheme(
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFFF9FAFB)),
    headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Color(0xFFF9FAFB)),
    headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFFF9FAFB)),

    titleLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFFF9FAFB)),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFFF9FAFB)),
    titleSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: Color(0xFFF9FAFB)),

    bodyLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFFF9FAFB)),
    bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: Color(0xFFF9FAFB)),
    bodySmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF9CA3AF)),

    labelLarge: TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: Color(0xFFF9FAFB)), 
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: Color(0xFF9CA3AF)),
  );
}

