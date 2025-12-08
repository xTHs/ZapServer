import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_typography.dart';
import '../tokens/app_spacing.dart';

class ZapTheme {
  ZapTheme._();

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: ZapTypography.fontFamily,
      brightness: Brightness.light,

      // Cores
      primaryColor: ZapColors.yellow,
      scaffoldBackgroundColor: ZapColors.lightBackground,
      cardColor: ZapColors.lightSurface,
      dividerColor: ZapColors.lightDivider,

      colorScheme: ColorScheme.light(
        primary: ZapColors.yellow,
        secondary: ZapColors.yellowDark,
        surface: ZapColors.lightSurface,
        error: ZapColors.error,
        onPrimary: ZapColors.black,
        onSecondary: ZapColors.black,
        onSurface: ZapColors.lightTextPrimary,
        onError: ZapColors.white,
      ),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: ZapColors.lightSurface,
        foregroundColor: ZapColors.lightTextPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: ZapTypography.headingMedium.copyWith(color: ZapColors.lightTextPrimary),
      ),

      // Card
      cardTheme: CardThemeData(
        color: ZapColors.lightSurface,
        elevation: ZapElevation.low,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(ZapRadius.l)),
      ),

      // Botões
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ZapColors.yellow,
          foregroundColor: ZapColors.black,
          elevation: ZapElevation.none,
          padding: const EdgeInsets.symmetric(horizontal: ZapSpacing.l, vertical: ZapSpacing.m),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(ZapRadius.m)),
          textStyle: ZapTypography.button,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ZapColors.lightTextPrimary,
          side: const BorderSide(color: ZapColors.lightBorder),
          padding: const EdgeInsets.symmetric(horizontal: ZapSpacing.l, vertical: ZapSpacing.m),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(ZapRadius.m)),
          textStyle: ZapTypography.button,
        ),
      ),

      // Input
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ZapColors.lightSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ZapRadius.m),
          borderSide: const BorderSide(color: ZapColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ZapRadius.m),
          borderSide: const BorderSide(color: ZapColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ZapRadius.m),
          borderSide: const BorderSide(color: ZapColors.yellow, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ZapRadius.m),
          borderSide: const BorderSide(color: ZapColors.error),
        ),
        contentPadding: const EdgeInsets.all(ZapSpacing.m),
        hintStyle: ZapTypography.bodyMedium.copyWith(color: ZapColors.lightTextTertiary),
      ),

      // FloatingActionButton
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: ZapColors.yellow,
        foregroundColor: ZapColors.black,
        elevation: ZapElevation.medium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(ZapRadius.l)),
      ),

      // TabBar
      tabBarTheme: TabBarThemeData(
        labelColor: ZapColors.lightTextPrimary,
        unselectedLabelColor: ZapColors.lightTextSecondary,
        indicatorColor: ZapColors.yellow,
        labelStyle: ZapTypography.labelLarge,
        unselectedLabelStyle: ZapTypography.labelLarge,
      ),

      // Divider
      dividerTheme: const DividerThemeData(color: ZapColors.lightDivider, thickness: 1, space: 1),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: ZapTypography.fontFamily,
      brightness: Brightness.dark,

      // Cores
      primaryColor: ZapColors.yellow,
      scaffoldBackgroundColor: ZapColors.darkBackground,
      cardColor: ZapColors.darkSurface,
      dividerColor: ZapColors.darkDivider,

      colorScheme: ColorScheme.dark(
        primary: ZapColors.yellow,
        secondary: ZapColors.yellowDark,
        surface: ZapColors.darkSurface,
        error: ZapColors.error,
        onPrimary: ZapColors.black,
        onSecondary: ZapColors.black,
        onSurface: ZapColors.darkTextPrimary,
        onError: ZapColors.white,
      ),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: ZapColors.darkSurface,
        foregroundColor: ZapColors.darkTextPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: ZapTypography.headingMedium.copyWith(color: ZapColors.darkTextPrimary),
      ),

      // Card
      cardTheme: CardThemeData(
        color: ZapColors.darkSurface,
        elevation: ZapElevation.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ZapRadius.l),
          side: const BorderSide(color: ZapColors.darkBorder),
        ),
      ),

      // Botões
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ZapColors.yellow,
          foregroundColor: ZapColors.black,
          elevation: ZapElevation.none,
          padding: const EdgeInsets.symmetric(horizontal: ZapSpacing.l, vertical: ZapSpacing.m),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(ZapRadius.m)),
          textStyle: ZapTypography.button,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ZapColors.darkTextPrimary,
          side: const BorderSide(color: ZapColors.darkBorder),
          padding: const EdgeInsets.symmetric(horizontal: ZapSpacing.l, vertical: ZapSpacing.m),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(ZapRadius.m)),
          textStyle: ZapTypography.button,
        ),
      ),

      // Input
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ZapColors.darkSurfaceElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ZapRadius.m),
          borderSide: const BorderSide(color: ZapColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ZapRadius.m),
          borderSide: const BorderSide(color: ZapColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ZapRadius.m),
          borderSide: const BorderSide(color: ZapColors.yellow, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ZapRadius.m),
          borderSide: const BorderSide(color: ZapColors.error),
        ),
        contentPadding: const EdgeInsets.all(ZapSpacing.m),
        hintStyle: ZapTypography.bodyMedium.copyWith(color: ZapColors.darkTextTertiary),
      ),

      // FloatingActionButton
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: ZapColors.yellow,
        foregroundColor: ZapColors.black,
        elevation: ZapElevation.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(ZapRadius.l)),
      ),

      // TabBar
      tabBarTheme: TabBarThemeData(
        labelColor: ZapColors.darkTextPrimary,
        unselectedLabelColor: ZapColors.darkTextSecondary,
        indicatorColor: ZapColors.yellow,
        labelStyle: ZapTypography.labelLarge,
        unselectedLabelStyle: ZapTypography.labelLarge,
      ),

      // Divider
      dividerTheme: const DividerThemeData(color: ZapColors.darkDivider, thickness: 1, space: 1),
    );
  }
}
