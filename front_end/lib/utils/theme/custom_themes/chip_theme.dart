import 'package:flutter/material.dart';
import 'package:front_end/utils/theme/app_colors.dart';

class TChipTheme {
  TChipTheme._();

  static ChipThemeData lightChipTheme = ChipThemeData(
    disabledColor: AppColors.lightTextSecondary.withValues(alpha: 0.4),
    labelStyle: const TextStyle(color: AppColors.lightTextPrimary),
    selectedColor: AppColors.lightPrimary,
    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
    checkmarkColor: AppColors.white,
  );

  static ChipThemeData darkChipTheme = ChipThemeData(
    disabledColor: AppColors.darkTextSecondary.withValues(alpha: 0.4),
    labelStyle: const TextStyle(color: AppColors.darkTextPrimary),
    selectedColor: AppColors.darkPrimary,
    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
    checkmarkColor: AppColors.black,
  );
}


