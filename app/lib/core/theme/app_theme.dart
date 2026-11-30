import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static const fontFamily = 'Inter';
  static const monoFamily = 'JetBrainsMono';

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      surface: AppColors.background,
      error: AppColors.danger,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AppColors.background,
      splashFactory: InkRipple.splashFactory,
    );
    // Figma uses letter-spacing 0 everywhere; Material 3 defaults add up to
    // 0.5 (bodyMedium 0.25), which makes text ~3% wider than the design.
    TextStyle? zero(TextStyle? s) => s?.copyWith(letterSpacing: 0);
    final t = base.textTheme;
    final textTheme = t.copyWith(
      displayLarge: zero(t.displayLarge),
      displayMedium: zero(t.displayMedium),
      displaySmall: zero(t.displaySmall),
      headlineLarge: zero(t.headlineLarge),
      headlineMedium: zero(t.headlineMedium),
      headlineSmall: zero(t.headlineSmall),
      titleLarge: zero(t.titleLarge),
      titleMedium: zero(t.titleMedium),
      titleSmall: zero(t.titleSmall),
      bodyLarge: zero(t.bodyLarge),
      bodyMedium: zero(t.bodyMedium),
      bodySmall: zero(t.bodySmall),
      labelLarge: zero(t.labelLarge),
      labelMedium: zero(t.labelMedium),
      labelSmall: zero(t.labelSmall),
    );
    return base.copyWith(
      textTheme: textTheme.apply(
        fontFamily: fontFamily,
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textDark,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          color: Colors.white,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
