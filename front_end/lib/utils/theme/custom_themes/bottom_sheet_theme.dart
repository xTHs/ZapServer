import 'package:front_end/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class TBottomSheetTheme {
  TBottomSheetTheme._();

  static BottomSheetThemeData lightBottomSheetTheme = BottomSheetThemeData(
    showDragHandle: true,
    backgroundColor: ConsColors.whiteText,
    modalBackgroundColor: ConsColors.whiteText,
    constraints: const BoxConstraints(minWidth: double.infinity),
    shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(16),
    ),
  );


}


