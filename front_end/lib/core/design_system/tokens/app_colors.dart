import 'package:flutter/material.dart';

/// Sistema de cores ZapServ - Preto + Amarelo + Branco
class ZapColors {
  ZapColors._();

  // ============ CORES PRINCIPAIS ============
  static const yellow = Color(0xFFFBBF24);
  static const yellowDark = Color(0xFFF59E0B);
  static const black = Color(0xFF000000);
  static const white = Color(0xFFFFFFFF);

  // ============ TEMA CLARO ============
  static const lightBackground = Color(0xFFF3F4F6);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceElevated = Color(0xFFF9FAFB);

  static const lightTextPrimary = Color(0xFF111827);
  static const lightTextSecondary = Color(0xFF4B5563);
  static const lightTextTertiary = Color(0xFF9CA3AF);

  static const lightBorder = Color(0xFFE5E7EB);
  static const lightDivider = Color(0xFFF3F4F6);

  // ============ TEMA ESCURO ============
  static const darkBackground = Color(0xFF0B0B0F);
  static const darkSurface = Color(0xFF1A1A1F);
  static const darkSurfaceElevated = Color(0xFF25252D);

  static const darkTextPrimary = Color(0xFFF9FAFB);
  static const darkTextSecondary = Color(0xFF9CA3AF);
  static const darkTextTertiary = Color(0xFF6B7280);

  static const darkBorder = Color(0xFF1F2933);
  static const darkDivider = Color(0xFF374151);

  // ============ STATUS ============
  static const success = Color(0xFF22C55E);
  static const successLight = Color(0xFFECFDF3);
  static const warning = Color(0xFFF59E0B);
  static const warningLight = Color(0xFFFFFBEB);
  static const error = Color(0xFFEF4444);
  static const errorLight = Color(0xFFFEF2F2);
  static const info = Color(0xFF3B82F6);
  static const infoLight = Color(0xFFEFF6FF);

  // ============ OVERLAY ============
  static const overlay = Color(0x80000000);
  static const overlayLight = Color(0x40000000);
}
