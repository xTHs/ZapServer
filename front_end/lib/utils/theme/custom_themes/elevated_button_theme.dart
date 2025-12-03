import 'package:flutter/material.dart';
import 'package:front_end/utils/theme/app_colors.dart';

class TElevatedButtonTheme {
  TElevatedButtonTheme._();

  static ElevatedButtonThemeData lightElevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: 0,
      backgroundColor: AppColors.lightPrimary,
      foregroundColor: AppColors.black,
      disabledBackgroundColor: AppColors.lightTextSecondary,
      disabledForegroundColor: AppColors.lightTextTertiary,
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(vertical: 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );

  static ElevatedButtonThemeData darkElevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: 0,
      backgroundColor: AppColors.darkPrimary,
      foregroundColor: AppColors.black,
      disabledBackgroundColor: AppColors.darkTextSecondary,
      disabledForegroundColor: AppColors.darkTextTertiary,
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(vertical: 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}
