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

  // Mapeamento para IDs do banco (baseado nas categorias inseridas)
  static const Map<String, int> _categoryIds = {
    TTexts.cleaning: 1,
    TTexts.electrical: 2,
    TTexts.plumbing: 3,
    TTexts.gardening: 4,
    TTexts.painting: 5,
    TTexts.maintenance: 6,
    TTexts.security: 6, // Usar marcenaria como fallback
    TTexts.renovation: 6, // Usar marcenaria como fallback
  };

  static List<DropdownMenuItem<String>> get dropdownItems {
    return all.map((category) => 
      DropdownMenuItem(value: category, child: Text(category))
    ).toList();
  }

  static int getCategoryId(String categoryName) {
    return _categoryIds[categoryName] ?? 1; // Default para Limpeza
  }
}