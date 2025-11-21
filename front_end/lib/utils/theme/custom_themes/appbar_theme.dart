import 'package:front_end/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class TAppBarTheme {
  TAppBarTheme._();

  static const lightAppBarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: false,
    scrolledUnderElevation: 0,
    backgroundColor: ConsColors.transparent,
    surfaceTintColor: ConsColors.transparent,
    iconTheme: IconThemeData(color: ConsColors.blackText, size: 24),
    actionsIconTheme: IconThemeData(color: ConsColors.blackText, size: 24),
    titleTextStyle: TextStyle(
      fontSize: 18.0,
      fontWeight: FontWeight.w600,
      color: ConsColors.blackText,
    ),
  );


}


