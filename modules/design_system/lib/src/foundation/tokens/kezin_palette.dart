import 'dart:ui';

/// Layer 1. One field per Figma `Schemes/*` variable plus the Kezin brand
/// pair. The only place in the workspace that holds hex values.
final class KezinPalette {
  const KezinPalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.onSurface,
    required this.surfaceVariant,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.inverseSurface,
    required this.inverseOnSurface,
    required this.inversePrimary,
    required this.surfaceTint,
    required this.shadow,
    required this.scrim,
    required this.surfaceDim,
    required this.surfaceBright,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.primaryFixed,
    required this.primaryFixedDim,
    required this.onPrimaryFixed,
    required this.onPrimaryFixedVariant,
    required this.secondaryFixed,
    required this.secondaryFixedDim,
    required this.onSecondaryFixed,
    required this.onSecondaryFixedVariant,
    required this.tertiaryFixed,
    required this.tertiaryFixedDim,
    required this.onTertiaryFixed,
    required this.onTertiaryFixedVariant,
    required this.brand,
    required this.onBrand,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color tertiary;
  final Color onTertiary;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;
  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;

  /// Not passed to `ColorScheme`; use [surface].
  final Color background;

  /// Not passed to `ColorScheme`; use [onSurface].
  final Color onBackground;
  final Color surface;
  final Color onSurface;

  /// Not passed to `ColorScheme`; use [surfaceContainerHighest].
  final Color surfaceVariant;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color inverseSurface;
  final Color inverseOnSurface;
  final Color inversePrimary;
  final Color surfaceTint;
  final Color shadow;
  final Color scrim;
  final Color surfaceDim;
  final Color surfaceBright;
  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color primaryFixed;
  final Color primaryFixedDim;
  final Color onPrimaryFixed;
  final Color onPrimaryFixedVariant;
  final Color secondaryFixed;
  final Color secondaryFixedDim;
  final Color onSecondaryFixed;
  final Color onSecondaryFixedVariant;
  final Color tertiaryFixed;
  final Color tertiaryFixedDim;
  final Color onTertiaryFixed;
  final Color onTertiaryFixedVariant;

  /// Kezin brand. No Material role exists for it.
  final Color brand;
  final Color onBrand;

  static const KezinPalette light = KezinPalette(
    primary: Color(0xFF181818),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE6E6E6),
    onPrimaryContainer: Color(0xFF181818),
    secondary: Color(0xFF525252),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFEEEEEE),
    onSecondaryContainer: Color(0xFF232323),
    tertiary: Color(0xFF825500),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFB84D),
    onTertiaryContainer: Color(0xFF525252),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    background: Color(0xFFFAFAFA),
    onBackground: Color(0xFF1D1D1D),
    surface: Color(0xFFFAFAFA),
    onSurface: Color(0xFF1D1D1D),
    surfaceVariant: Color(0xFFE6E6E6),
    onSurfaceVariant: Color(0xFF4A4A4A),
    outline: Color(0xFF7B7B7B),
    outlineVariant: Color(0xFFC8C8C8),
    inverseSurface: Color(0xFF303030),
    inverseOnSurface: Color(0xFFF4F4F4),
    inversePrimary: Color(0xFFE5E5E5),
    surfaceTint: Color(0xFF181818),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceDim: Color(0xFFDADADA),
    surfaceBright: Color(0xFFFAFAFA),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF7F7F7),
    surfaceContainer: Color(0xFFF2F2F2),
    surfaceContainerHigh: Color(0xFFECECEC),
    surfaceContainerHighest: Color(0xFFE6E6E6),
    primaryFixed: Color(0xFFE6E6E6),
    primaryFixedDim: Color(0xFFC8C8C8),
    onPrimaryFixed: Color(0xFF1C1C1C),
    onPrimaryFixedVariant: Color(0xFF474747),
    secondaryFixed: Color(0xFFE6E6E6),
    secondaryFixedDim: Color(0xFFC8C8C8),
    onSecondaryFixed: Color(0xFF1C1C1C),
    onSecondaryFixedVariant: Color(0xFF474747),
    tertiaryFixed: Color(0xFFFFDDB3),
    tertiaryFixedDim: Color(0xFFFFB951),
    onTertiaryFixed: Color(0xFF1B1B1B),
    onTertiaryFixedVariant: Color(0xFF464646),
    brand: Color(0xFF5726D2),
    onBrand: Color(0xFFFFFFFF),
  );

  static const KezinPalette dark = KezinPalette(
    primary: Color(0xFFF5F5F5),
    onPrimary: Color(0xFF181818),
    primaryContainer: Color(0xFF333333),
    onPrimaryContainer: Color(0xFFF5F5F5),
    secondary: Color(0xFFC2C2C2),
    onSecondary: Color(0xFF181818),
    secondaryContainer: Color(0xFF2F2F2F),
    onSecondaryContainer: Color(0xFFEEEEEE),
    tertiary: Color(0xFFC5C5C5),
    onTertiary: Color(0xFF303030),
    tertiaryContainer: Color(0xFF444444),
    onTertiaryContainer: Color(0xFFE2E2E2),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    errorContainer: Color(0xFF8C1D18),
    onErrorContainer: Color(0xFFF9DEDC),
    background: Color(0xFF121212),
    onBackground: Color(0xFFE6E6E6),
    surface: Color(0xFF121212),
    onSurface: Color(0xFFE6E6E6),
    surfaceVariant: Color(0xFF494949),
    onSurfaceVariant: Color(0xFFC7C7C7),
    outline: Color(0xFF929292),
    outlineVariant: Color(0xFF494949),
    inverseSurface: Color(0xFFE6E6E6),
    inverseOnSurface: Color(0xFF303030),
    inversePrimary: Color(0xFF232323),
    surfaceTint: Color(0xFFF5F5F5),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceDim: Color(0xFF121212),
    surfaceBright: Color(0xFF3A3A3A),
    surfaceContainerLowest: Color(0xFF0D0D0D),
    surfaceContainerLow: Color(0xFF1A1A1A),
    surfaceContainer: Color(0xFF202020),
    surfaceContainerHigh: Color(0xFF2A2A2A),
    surfaceContainerHighest: Color(0xFF353535),
    primaryFixed: Color(0xFFE6E6E6),
    primaryFixedDim: Color(0xFFC8C8C8),
    onPrimaryFixed: Color(0xFF1B1B1B),
    onPrimaryFixedVariant: Color(0xFF474747),
    secondaryFixed: Color(0xFFE6E6E6),
    secondaryFixedDim: Color(0xFFC8C8C8),
    onSecondaryFixed: Color(0xFF1C1C1C),
    onSecondaryFixedVariant: Color(0xFF474747),
    tertiaryFixed: Color(0xFFE1E1E1),
    tertiaryFixedDim: Color(0xFFC5C5C5),
    onTertiaryFixed: Color(0xFF1C1C1C),
    onTertiaryFixedVariant: Color(0xFF474747),
    // Lighter than the Light brand: it is also text on dark surfaces (NFR-06).
    brand: Color(0xFFB69DF8),
    onBrand: Color(0xFF181818),
  );
}
