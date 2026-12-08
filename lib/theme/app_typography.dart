import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Typography tokens matching stitch_design with full Kyrgyz Cyrillic (Ө, Ү, Ң)
/// metrics and tabular numbers for counters, timers, and point balances.
abstract final class AppTypography {
  static const List<String> _sansFallback = [
    '.AppleSystemUIFont',
    'Inter',
    'Roboto',
    'Noto Sans',
    'sans-serif',
  ];

  static const List<String> _monoFallback = [
    'Roboto Mono',
    'SF Mono',
    'Menlo',
    'monospace',
  ];

  static const TextStyle displayLg = TextStyle(
    fontSize: 36,
    height: 42 / 36,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
    fontFamilyFallback: _sansFallback,
  );

  static const TextStyle displayLgMobile = TextStyle(
    fontSize: 28,
    height: 34 / 28,
    letterSpacing: -0.4,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
    fontFamilyFallback: _sansFallback,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle headlineLg = TextStyle(
    fontSize: 24,
    height: 30 / 24,
    letterSpacing: -0.3,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
    fontFamilyFallback: _sansFallback,
  );

  static const TextStyle headlineMd = TextStyle(
    fontSize: 20,
    height: 26 / 20,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
    fontFamilyFallback: _sansFallback,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle titleLg = TextStyle(
    fontSize: 18,
    height: 24 / 18,
    letterSpacing: -0.1,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
    fontFamilyFallback: _sansFallback,
  );

  static const TextStyle titleMd = TextStyle(
    fontSize: 16,
    height: 22 / 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
    fontFamilyFallback: _sansFallback,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle bodyLg = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurface,
    fontFamilyFallback: _sansFallback,
  );

  static const TextStyle bodyMd = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurface,
    fontFamilyFallback: _sansFallback,
  );

  static const TextStyle labelLg = TextStyle(
    fontSize: 15,
    height: 20 / 15,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
    fontFamilyFallback: _sansFallback,
  );

  static const TextStyle labelMd = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
    fontFamilyFallback: _sansFallback,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle labelSm = TextStyle(
    fontSize: 11,
    height: 14 / 11,
    letterSpacing: 0.2,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurfaceVariant,
    fontFamilyFallback: _sansFallback,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle monoLg = TextStyle(
    fontSize: 24,
    height: 28 / 24,
    letterSpacing: 0.5,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
    fontFamily: 'monospace',
    fontFamilyFallback: _monoFallback,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle monoSm = TextStyle(
    fontSize: 13,
    height: 16 / 13,
    letterSpacing: 0.2,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
    fontFamily: 'monospace',
    fontFamilyFallback: _monoFallback,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
