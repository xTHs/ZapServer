import 'package:flutter/material.dart';

class ConsColors {
  ConsColors._();

  // Nova paleta - Preto + Amarelo profissional
  static const Color background = Color(0xFF0B0B0F); // Fundo escuro principal
  static const Color surface = Color(0xFF1A1A1F); // Cards e superfícies
  static const Color surfaceLight = Color(0xFF25252D); // Superfícies elevadas
  
  static const Color primary = Color(0xFFFBBF24); // Amarelo moderno (accent)
  static const Color primaryDark = Color(0xFFF59E0B); // Amarelo mais escuro
  
  static const Color textPrimary = Color(0xFFF9FAFB); // Texto principal (quase branco)
  static const Color textSecondary = Color(0xFF9CA3AF); // Texto secundário (cinza)
  static const Color textTertiary = Color(0xFF6B7280); // Texto terciário
  
  static const Color border = Color(0xFF1F2933); // Bordas e divisores
  static const Color borderLight = Color(0xFF374151); // Bordas mais claras
  
  // Status colors
  static const Color success = Color(0xFF10B981); // Verde discreto
  static const Color warning = Color(0xFFF59E0B); // Amarelo/laranja
  static const Color error = Color(0xFFEF4444); // Vermelho suave
  static const Color info = Color(0xFF3B82F6); // Azul
  
  // Compatibilidade com código existente
  static const Color whiteText = textPrimary;
  static const Color blackText = Color(0xFF000000);
  static const Color primaryText = primary;
  
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color gray = textSecondary;
  static const Color darkGray = Color(0xFF374151);
  static const Color lightGray = Color(0xFF4B5563);
  
  static const Color blue = info;
  static const Color orange = warning;
  static const Color green = success;
  static const Color red = error;
  
  static const Color transparent = Color(0x00000000);
  static const Color dividerColor = border;
  
  // Cores específicas
  static const Color searchBarBackground = surface;
  static const Color profileAvatarBg = surfaceLight;
  static const Color iconGrey = textSecondary;
  static const Color textGrey = textSecondary;
  
  // Variantes antigas (manter compatibilidade)
  static const Color fadedBlack = Color(0xFF151515);
  static const Color lilac = Color(0xFFD9C8FF);
  static const Color deepPurple = Color.fromRGBO(149, 117, 205, 1);
  static const Color primaryVariant = primaryDark;
  static const Color secondary = primary;
  static const Color secondaryVariant = primaryDark;
  static const Color onPrimary = blackText;
  static const Color onSecondary = blackText;
  static const Color onBackground = textPrimary;
  static const Color onSurface = textPrimary;
  static const Color onError = white;
  static const Color light = surfaceLight;
  static const Color greyShade300 = Color(0xFF4B5563);
  static const Color greyShade600 = textSecondary;
  static const Color blackWithOpacity08 = Color(0x14000000);
  static const Color blackWithOpacity5 = Color(0x80000000);
  static const Color blackWithOpacity8 = Color(0xCC000000);

  static const Gradient primaryGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFFBBF24)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}