import 'package:flutter/material.dart';

class ConsColors {
  ConsColors._();

  static const Color primary = Color.fromARGB(255, 255, 216, 43);
  static const Color primaryText = Color.fromARGB (255, 255, 216, 43);
  static const Color whiteText = Color(0xFFFFFFFF);
  static const Color blackText = Color(0xFF000000);

  static const Color fadedBlack = Color(0xFF151515);
  static const Color lilac = Color(0xFFD9C8FF);
  static const Color deepPurple = Color.fromRGBO(149, 117, 205, 1);
  static const Color red = Color.fromRGBO(244, 67, 54, 1);
  static const Color green = Color(0xFF4CAF50);

  static const Color primaryVariant = Color.fromARGB(255, 55, 0, 179);
  static const Color secondary = Color(0xFF03DAC6);
  static const Color secondaryVariant = Color(0xFF018786);
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFB00020);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSecondary = Color(0xFF000000);
  static const Color onBackground = Color(0xFF000000);
  static const Color onSurface = Color(0xFF000000);
  static const Color onError = Color(0xFFFFFFFF);

  // Additional custom colors
  static const Color lightGray = Color(0xFFEAE4EE);
  static const Color darkGray = Color(0xFF212121);
  static const Color gray = Color(0xFF9E9E9E);
  static const Color light = Color(0xFFF3F3F3);
  static const Color white = Color(0xFFFFFFFF);
  static const Color profileAvatarBg = Color(0xFFE9E0F1);
  static const Color dividerColor = Color(0x14000000); // Colors.black.withOpacity(.08)
  
  // Homepage colors
  static const Color searchBarBackground = Color(0xFFEAE4EE);
  static const Color iconGrey = Color(0xFFE0E0E0); // Colors.grey.shade300
  static const Color textGrey = Color(0xFF757575); // Colors.black.withOpacity(.7)

  // Standard Flutter Colors equivalents
  static const Color blue = Color(0xFF2196F3);
  static const Color orange = Color(0xFFFF9800);
  static const Color purple = Color(0xFF9C27B0);
  static const Color amber = Color(0xFFFFC107);
  static const Color transparent = Color(0x00000000);
  
  // Additional colors for snackbars and notifications
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);
  
  // Grey shades
  static const Color greyShade300 = Color(0xFFE0E0E0);
  static const Color greyShade600 = Color(0xFF757575);
  
  // Black variants
  static const Color black = Color(0xFF000000);
  static const Color blackWithOpacity08 = Color(0x14000000);
  static const Color blackWithOpacity5 = Color(0x80000000);
  static const Color blackWithOpacity8 = Color(0xCC000000);

  static const Gradient primaryGradient = LinearGradient(
    colors: [Color.fromARGB(255, 238, 182, 0), Color.fromARGB(255, 255, 216, 43)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

}