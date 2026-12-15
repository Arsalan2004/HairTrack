import 'package:flutter/material.dart';

/// Semantic color palette constants for HairTrack Light and Dark themes.
abstract final class AppColors {
  // Light Brand & Accent (Soft Green / Teal)
  static const Color primary = Color(0xFF1F7A6B);
  static const Color primaryDark = Color(0xFF155A4F);
  static const Color primaryLight = Color(0xFF479D8E);
  static const Color primaryContainer = Color(0xFFE3F2EE);
  static const Color onPrimaryContainer = Color(0xFF0E3D35);

  static const Color secondary = Color(0xFF3E6B64);
  static const Color secondaryContainer = Color(0xFFEDF4F2);
  static const Color onSecondaryContainer = Color(0xFF1E3B36);

  // Light Backgrounds & Surfaces
  static const Color scaffoldBackground = Color(0xFFF6F8F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF0F4F2);
  static const Color surfaceVariant = Color(0xFFE9EFEC);

  // Light Text & Iconography
  static const Color textPrimary = Color(0xFF16201E);
  static const Color textSecondary = Color(0xFF566562);
  static const Color textTertiary = Color(0xFF81908C);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Light Borders & Dividers
  static const Color border = Color(0xFFE0E7E4);
  static const Color borderStrong = Color(0xFFC8D3CE);
  static const Color divider = Color(0xFFEAEEEC);

  // Light Semantic Status Colors
  static const Color success = Color(0xFF1F8A5B);
  static const Color successContainer = Color(0xFFE4F5EC);
  static const Color warning = Color(0xFFC67D19);
  static const Color warningContainer = Color(0xFFFCF2E2);
  static const Color error = Color(0xFFC94A4A);
  static const Color errorContainer = Color(0xFFFCEAEA);
  static const Color info = Color(0xFF2B7A9B);
  static const Color infoContainer = Color(0xFFE6F3F8);

  // Subtle Shadow
  static const Color shadow = Color(0x0D102420);

  // Dark Mode Palette (Calm Clinical Slate-Teal)
  static const Color darkPrimary = Color(0xFF48B9A3);
  static const Color darkOnPrimary = Color(0xFF082620);
  static const Color darkPrimaryContainer = Color(0xFF173D35);
  static const Color darkOnPrimaryContainer = Color(0xFFBFECE2);

  static const Color darkSecondary = Color(0xFF8DBCB3);
  static const Color darkSecondaryContainer = Color(0xFF1C2D2A);
  static const Color darkOnSecondaryContainer = Color(0xFFD0E6E1);

  static const Color darkScaffoldBackground = Color(0xFF0E1413);
  static const Color darkSurface = Color(0xFF161F1D);
  static const Color darkSurfaceMuted = Color(0xFF1D2926);
  static const Color darkSurfaceVariant = Color(0xFF253431);

  static const Color darkTextPrimary = Color(0xFFE9F1EF);
  static const Color darkTextSecondary = Color(0xFFA0B1AD);
  static const Color darkTextTertiary = Color(0xFF728580);

  static const Color darkBorder = Color(0xFF283734);
  static const Color darkBorderStrong = Color(0xFF394D49);
  static const Color darkDivider = Color(0xFF23302D);

  static const Color darkSuccess = Color(0xFF53C993);
  static const Color darkSuccessContainer = Color(0xFF133325);
  static const Color darkWarning = Color(0xFFE6A74E);
  static const Color darkWarningContainer = Color(0xFF382813);
  static const Color darkError = Color(0xFFE57B7B);
  static const Color darkErrorContainer = Color(0xFF3C1C1E);
  static const Color darkInfo = Color(0xFF63B8DA);
  static const Color darkInfoContainer = Color(0xFF15303C);
}

/// ThemeExtension providing adaptive semantic colors for Light and Dark modes.
class HairTrackPalette extends ThemeExtension<HairTrackPalette> {
  const HairTrackPalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.scaffoldBackground,
    required this.surface,
    required this.surfaceMuted,
    required this.surfaceVariant,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.border,
    required this.borderStrong,
    required this.divider,
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.error,
    required this.errorContainer,
    required this.info,
    required this.infoContainer,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color scaffoldBackground;
  final Color surface;
  final Color surfaceMuted;
  final Color surfaceVariant;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color border;
  final Color borderStrong;
  final Color divider;
  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color error;
  final Color errorContainer;
  final Color info;
  final Color infoContainer;

  static const HairTrackPalette light = HairTrackPalette(
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: AppColors.onPrimaryContainer,
    secondary: AppColors.secondary,
    secondaryContainer: AppColors.secondaryContainer,
    onSecondaryContainer: AppColors.onSecondaryContainer,
    scaffoldBackground: AppColors.scaffoldBackground,
    surface: AppColors.surface,
    surfaceMuted: AppColors.surfaceMuted,
    surfaceVariant: AppColors.surfaceVariant,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textTertiary: AppColors.textTertiary,
    border: AppColors.border,
    borderStrong: AppColors.borderStrong,
    divider: AppColors.divider,
    success: AppColors.success,
    successContainer: AppColors.successContainer,
    warning: AppColors.warning,
    warningContainer: AppColors.warningContainer,
    error: AppColors.error,
    errorContainer: AppColors.errorContainer,
    info: AppColors.info,
    infoContainer: AppColors.infoContainer,
  );

  static const HairTrackPalette dark = HairTrackPalette(
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary,
    primaryContainer: AppColors.darkPrimaryContainer,
    onPrimaryContainer: AppColors.darkOnPrimaryContainer,
    secondary: AppColors.darkSecondary,
    secondaryContainer: AppColors.darkSecondaryContainer,
    onSecondaryContainer: AppColors.darkOnSecondaryContainer,
    scaffoldBackground: AppColors.darkScaffoldBackground,
    surface: AppColors.darkSurface,
    surfaceMuted: AppColors.darkSurfaceMuted,
    surfaceVariant: AppColors.darkSurfaceVariant,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textTertiary: AppColors.darkTextTertiary,
    border: AppColors.darkBorder,
    borderStrong: AppColors.darkBorderStrong,
    divider: AppColors.darkDivider,
    success: AppColors.darkSuccess,
    successContainer: AppColors.darkSuccessContainer,
    warning: AppColors.darkWarning,
    warningContainer: AppColors.darkWarningContainer,
    error: AppColors.darkError,
    errorContainer: AppColors.darkErrorContainer,
    info: AppColors.darkInfo,
    infoContainer: AppColors.darkInfoContainer,
  );

  @override
  HairTrackPalette copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? scaffoldBackground,
    Color? surface,
    Color? surfaceMuted,
    Color? surfaceVariant,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? border,
    Color? borderStrong,
    Color? divider,
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? error,
    Color? errorContainer,
    Color? info,
    Color? infoContainer,
  }) {
    return HairTrackPalette(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondary: secondary ?? this.secondary,
      secondaryContainer: secondaryContainer ?? this.secondaryContainer,
      onSecondaryContainer: onSecondaryContainer ?? this.onSecondaryContainer,
      scaffoldBackground: scaffoldBackground ?? this.scaffoldBackground,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      divider: divider ?? this.divider,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      error: error ?? this.error,
      errorContainer: errorContainer ?? this.errorContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
    );
  }

  @override
  HairTrackPalette lerp(
    covariant ThemeExtension<HairTrackPalette>? other,
    double t,
  ) {
    if (other is! HairTrackPalette) return this;
    return HairTrackPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      onPrimaryContainer: Color.lerp(
        onPrimaryContainer,
        other.onPrimaryContainer,
        t,
      )!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryContainer: Color.lerp(
        secondaryContainer,
        other.secondaryContainer,
        t,
      )!,
      onSecondaryContainer: Color.lerp(
        onSecondaryContainer,
        other.onSecondaryContainer,
        t,
      )!,
      scaffoldBackground: Color.lerp(
        scaffoldBackground,
        other.scaffoldBackground,
        t,
      )!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      error: Color.lerp(error, other.error, t)!,
      errorContainer: Color.lerp(errorContainer, other.errorContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
    );
  }
}

/// Convenient context accessor for [HairTrackPalette].
extension HairTrackPaletteContext on BuildContext {
  HairTrackPalette get palette =>
      Theme.of(this).extension<HairTrackPalette>() ?? HairTrackPalette.light;
}
