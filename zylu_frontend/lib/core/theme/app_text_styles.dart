import 'package:flutter/material.dart';

/// Offline-safe typography styles matching ionio.ai's hierarchy:
/// clean sans for UI, serif accent for brand title, monospace for codes/IDs.
class AppTextStyles {
  AppTextStyles._();

  static const String monoFamily = 'monospace';
  static const List<String> sansFallback = <String>[
    'Inter',
    'SF Pro Text',
    'Roboto',
    'Noto Sans',
    'Noto Sans Devanagari',
    'Noto Sans Telugu',
    'Noto Sans Tamil',
    'Noto Sans Kannada',
  ];

  static const TextStyle inputText = TextStyle(
    fontSize: 14,
    height: 1.0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const StrutStyle inputStrut = StrutStyle(
    fontSize: 14,
    height: 1.0,
    forceStrutHeight: true,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const double inputCursorHeight = 14;

  static TextStyle brandTitle(Color color) => TextStyle(
    color: color,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    fontFamilyFallback: sansFallback,
  );

  static TextStyle sectionLabel(Color color) => TextStyle(
    color: color,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.1,
    fontFamily: monoFamily,
  );

  static TextStyle codeBadge(Color color) => TextStyle(
    color: color,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
    fontFamily: monoFamily,
  );
}
