import 'package:flutter/material.dart';
import 'app_colors.dart';

extension ThemeHelper on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  
  Color get primary => isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
  Color get primaryDark => isDark ? AppColors.darkPrimaryDark : AppColors.lightPrimaryDark;
  
  Color get background => isDark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get surface => isDark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get surfaceElevated => isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated;
  
  Color get textPrimary => isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
  Color get textSecondary => isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
  Color get textTertiary => isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary;
  
  Color get border => isDark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get borderLight => isDark ? AppColors.darkBorderLight : AppColors.lightBorderLight;
}
