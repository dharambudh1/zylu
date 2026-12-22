import 'package:flutter/material.dart';

/// Color tokens blending ionio.ai's minimalist ink/gold palette with crisp
/// emerald highlights for active employees with > 5 years of tenure.
class AppColors {
  AppColors._();

  // Brand (ionio.ai)
  static const Color ionioInk = Color(0xFF0F172A);
  static const Color ionioGold = Color(0xFFD4AF37);
  static const Color ionioGoldDeep = Color(0xFFC9A04C);
  static const Color silverTrophy = Color(0xFF94A3B8);
  static const Color bronzeTrophy = Color(0xFFB45309);
  static const Color brandPrimary = Color(0xFF18181B);
  static const Color brandAccent = Color(0xFF2563EB);
  static const Color brandAccentDark = Color(0xFF60A5FA);

  // Semantic & >5y green highlight
  static const Color emerald = Color(0xFF059669);
  static const Color emeraldDark = Color(0xFF34D399);
  static const Color emeraldSurface = Color(0xFFECFDF5);
  static const Color emeraldSurfaceDark = Color(0xFF06281C);
  static const Color emeraldBorder = Color(0xFF6EE7B7);
  static const Color emeraldBorderDark = Color(0xFF065F46);

  static const Color warning = Color(0xFFD97706);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerDark = Color(0xFFF87171);
  static const Color info = Color(0xFF2563EB);
  static const Color infoDark = Color(0xFF60A5FA);

  // Light surfaces & text
  static const Color lightBg = Color(0xFFFAFAFA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFF4F4F5);
  static const Color lightBorder = Color(0xFFE4E4E7);
  static const Color lightTextPrimary = Color(0xFF09090B);
  static const Color lightTextSecondary = Color(0xFF52525B);
  static const Color lightTextMuted = Color(0xFF71717A);

  // Dark surfaces & text
  static const Color darkBg = Color(0xFF09090B);
  static const Color darkSurface = Color(0xFF111113);
  static const Color darkSurfaceSubtle = Color(0xFF18181B);
  static const Color darkBorder = Color(0xFF27272A);
  static const Color darkTextPrimary = Color(0xFFFAFAFA);
  static const Color darkTextSecondary = Color(0xFFA1A1AA);
  static const Color darkTextMuted = Color(0xFF71717A);

  static Color successFor(Brightness b) =>
      b == Brightness.dark ? emeraldDark : emerald;

  static Color warningFor(Brightness b) =>
      b == Brightness.dark ? warningDark : warning;

  static Color dangerFor(Brightness b) =>
      b == Brightness.dark ? dangerDark : danger;

  static Color highlightBgFor(Brightness b) =>
      b == Brightness.dark ? emeraldSurfaceDark : emeraldSurface;

  static Color highlightBorderFor(Brightness b) =>
      b == Brightness.dark ? emeraldBorderDark : emeraldBorder;
}
