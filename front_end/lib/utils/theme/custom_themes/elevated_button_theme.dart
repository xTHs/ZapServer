import 'package:front_end/utils/constants/colors.dart';
import 'package:flutter/material.dart';
class TElevatedButtonTheme {
  TElevatedButtonTheme._();

  static ElevatedButtonThemeData lightElevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: 0,
      backgroundColor: ConsColors.black,
      foregroundColor: ConsColors.white,
      disabledBackgroundColor: ConsColors.gray,
      disabledForegroundColor: ConsColors.gray,
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: ConsColors.primary),
      padding: const EdgeInsets.symmetric(vertical: 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );


}

