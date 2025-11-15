import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';

class TChipTheme {
  TChipTheme._();

  static ChipThemeData lightChipTheme = ChipThemeData(
    disabledColor: ConsColors.gray.withValues(alpha: 0.4),
    labelStyle: const TextStyle(color: ConsColors.black),
    selectedColor: ConsColors.blue,
    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
    checkmarkColor: ConsColors.white,
  ); // ChipThemeData


}


