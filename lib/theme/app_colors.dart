import 'package:material_ui/material_ui.dart';

/// Exact MBANK & ҮН КОШ color palette extracted from stitch_design Tailwind tokens.
abstract final class AppColors {
  // MBANK Brand Accents
  static const Color mbankEmerald = Color(0xFF007A53);
  static const Color mbankVibrant = Color(0xFF18B263);
  static const Color mbankGold = Color(0xFFFFB800);
  static const Color goldContainer = Color(0xFFFFF4D6);
  static const Color onGoldContainer = Color(0xFF6B4B00);
  static const Color successContainer = Color(0xFFE6F4EF);
  static const Color onSuccessContainer = Color(0xFF005236);

  // Light Theme Semantic Tokens
  static const Color primary = Color(0xFF006B48);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFE6F4EF);
  static const Color onPrimaryContainer = Color(0xFF005236);

  static const Color secondary = Color(0xFF7C5800);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFFF4D6);
  static const Color onSecondaryContainer = Color(0xFF6B4B00);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color background = Color(0xFFF4F5F7);
  static const Color onBackground = Color(0xFF111827);
  static const Color surface = Color(0xFFF4F5F7);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF8F9FA);
  static const Color surfaceContainer = Color(0xFFEAECEF);
  static const Color surfaceContainerHigh = Color(0xFFE2E5E9);

  static const Color onSurface = Color(0xFF111827);
  static const Color onSurfaceVariant = Color(0xFF5F6672);
  static const Color outline = Color(0xFF717680);
  static const Color outlineVariant = Color(0xFFD5D9E0);

  // Dark Theme Semantic Tokens (from stitch_design config)
  static const Color darkPrimary = Color(0xFF79D9AB);
  static const Color darkOnPrimary = Color(0xFF003824);
  static const Color darkPrimaryContainer = Color(0xFF005236);
  static const Color darkOnPrimaryContainer = Color(0xFFBEFFDB);
  static const Color darkSurface = Color(0xFF0F1412);
  static const Color darkSurfaceContainerLowest = Color(0xFF161C19);

  // Reusable Brand Gradients
  static const LinearGradient emblemGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [mbankVibrant, primary],
  );

  static const LinearGradient progressGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primary, mbankVibrant],
  );

  static const LinearGradient bannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, mbankEmerald],
  );
}

/// Exact spacing and border-radius design tokens from stitch_design.
abstract final class AppSpacing {
  static const double gutterXs = 4.0;
  static const double gutterSm = 8.0;
  static const double gutterMd = 12.0;
  static const double gutterLg = 16.0;
  static const double gutterXl = 24.0;
  static const double section = 32.0;
  static const double pageMargin = 16.0;

  static const double radiusSm = 8.0;
  static const double radiusDefault = 12.0;
  static const double radiusMd = 14.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 20.0;
  static const double radius2xl = 24.0;
  static const double radiusFull = 9999.0;
}
