import 'package:flutter/material.dart';

import 'app_colors.dart';

enum AppThemeMode { light, dark, amoled }

class AppTheme {
  const AppTheme._();

  static ThemeData _polishTheme(ThemeData base, AppColors tokens) {
    final cs = base.colorScheme;
    return base.copyWith(
      scaffoldBackgroundColor: tokens.canvasBg,
      canvasColor: tokens.canvasBg,
      extensions: <ThemeExtension<dynamic>>[tokens],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: tokens.textPrimary,
      ),
      cardTheme: CardThemeData(
        color: tokens.elevatedSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: tokens.glassBorderStart),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.glassFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.glassBorderStart),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.glassBorderStart),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.accentCyan, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          side: BorderSide(color: tokens.glassBorderStart),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cs.surfaceContainerHighest.withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: tokens.glassBorderStart),
        ),
      ),
    );
  }

  static ThemeData get light => _polishTheme(
        ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          colorSchemeSeed: AppColors.light.accentCyan,
        ),
        AppColors.light,
      );

  static ThemeData get dark => _polishTheme(
        ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorSchemeSeed: AppColors.dark.accentCyan,
        ),
        AppColors.dark,
      );

  static ThemeData get amoled => _polishTheme(
        ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorSchemeSeed: AppColors.amoled.accentCyan,
        ),
        AppColors.amoled,
      );
}
