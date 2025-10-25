import 'package:flutter/material.dart';
import 'text_strings.dart';

class AppCategories {
  static const List<String> all = [
    TTexts.electrical,
    TTexts.maintenance,
    TTexts.cleaning,
    TTexts.painting,
    TTexts.plumbing,
    TTexts.gardening,
    TTexts.security,
    TTexts.renovation,
  ];

  static const List<IconData> icons = [
    Icons.electrical_services,
    Icons.build,
    Icons.cleaning_services,
    Icons.format_paint,
    Icons.plumbing,
    Icons.grass,
    Icons.security,
    Icons.home_repair_service,
  ];

  static List<DropdownMenuItem<String>> get dropdownItems {
    return all.map((category) => 
      DropdownMenuItem(value: category, child: Text(category))
    ).toList();
  }
}