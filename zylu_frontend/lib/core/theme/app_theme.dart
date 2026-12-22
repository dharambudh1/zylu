import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

/// Crisp Light and Dark [ThemeData] inspired by ionio.ai.
class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(
    brightness: Brightness.light,
    background: AppColors.lightBg,
    surface: AppColors.lightSurface,
    border: AppColors.lightBorder,
    primary: AppColors.ionioInk,
    onPrimary: Colors.white,
    accent: AppColors.ionioGoldDeep,
    error: AppColors.danger,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
  );

  static ThemeData dark() => _build(
    brightness: Brightness.dark,
    background: AppColors.darkBg,
    surface: AppColors.darkSurface,
    border: AppColors.darkBorder,
    primary: AppColors.darkTextPrimary,
    onPrimary: AppColors.darkBg,
    accent: AppColors.ionioGold,
    error: AppColors.dangerDark,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textMuted: AppColors.darkTextMuted,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color border,
    required Color primary,
    required Color onPrimary,
    required Color accent,
    required Color error,
    required Color textPrimary,
    required Color textSecondary,
    required Color textMuted,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
      surface: surface,
      primary: primary,
      onPrimary: onPrimary,
      secondary: accent,
      onSecondary: AppColors.ionioInk,
      error: error,
      outline: border,
    );

    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: border),
    );
    final pillShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(100),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamilyFallback: AppTextStyles.sansFallback,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.brandTitle(textPrimary),
        iconTheme: IconThemeData(color: textPrimary, size: 20),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border),
        ),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        isDense: true,
        alignLabelWithHint: true,
        constraints: const BoxConstraints(minHeight: 48),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 17,
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 44,
          minHeight: 48,
        ),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 44,
          minHeight: 48,
        ),
        border: outline,
        enabledBorder: outline,
        focusedBorder: outline.copyWith(
          borderSide: BorderSide(color: primary, width: 1.4),
        ),
        errorBorder: outline.copyWith(borderSide: BorderSide(color: error)),
        hintStyle: TextStyle(
          color: textMuted,
          fontSize: 14,
          height: 1.0,
          leadingDistribution: TextLeadingDistribution.even,
        ),
        labelStyle: TextStyle(
          color: textSecondary,
          fontSize: 14,
          height: 1.0,
          leadingDistribution: TextLeadingDistribution.even,
        ),
        floatingLabelStyle: TextStyle(
          color: textPrimary,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: brightness == Brightness.dark
            ? AppColors.darkSurfaceSubtle
            : AppColors.ionioInk,
        labelStyle: TextStyle(
          color: textSecondary,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          height: 1.0,
        ),
        secondaryLabelStyle: TextStyle(
          color: brightness == Brightness.dark
              ? AppColors.darkTextPrimary
              : Colors.white,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          height: 1.0,
        ),
        side: BorderSide(color: border),
        shape: pillShape,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        showCheckmark: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: pillShape,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: BorderSide(color: border),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: pillShape,
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 0,
        shape: pillShape,
      ),
    );
  }
}
