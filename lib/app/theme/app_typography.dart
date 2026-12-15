import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Clean Material 3 typography scale tailored for HairTrack.
///
/// Colors are parameterized in [textThemeFor] so both Light and Dark themes
/// inherit high-contrast, accessible text colors automatically.
abstract final class AppTypography {
  static const TextStyle displaySmall = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.5,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.3,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -0.2,
  );

  static const TextStyle titleLarge = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  static const TextStyle titleSmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );

  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: 0.1,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: 0.2,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: 0.2,
  );

  static TextTheme get textTheme => textThemeFor(HairTrackPalette.light);

  static TextTheme textThemeFor(HairTrackPalette palette) => TextTheme(
        displaySmall: displaySmall.copyWith(color: palette.textPrimary),
        headlineMedium: headlineMedium.copyWith(color: palette.textPrimary),
        headlineSmall: headlineSmall.copyWith(color: palette.textPrimary),
        titleLarge: titleLarge.copyWith(color: palette.textPrimary),
        titleMedium: titleMedium.copyWith(color: palette.textPrimary),
        titleSmall: titleSmall.copyWith(color: palette.textPrimary),
        bodyLarge: bodyLarge.copyWith(color: palette.textPrimary),
        bodyMedium: bodyMedium.copyWith(color: palette.textSecondary),
        bodySmall: bodySmall.copyWith(color: palette.textSecondary),
        labelLarge: labelLarge.copyWith(color: palette.textPrimary),
        labelMedium: labelMedium.copyWith(color: palette.textSecondary),
        labelSmall: labelSmall.copyWith(color: palette.textTertiary),
      );
}
