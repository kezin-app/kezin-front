import 'package:design_system/src/foundation/tokens/kezin_type_scale.dart';
import 'package:material_ui/material_ui.dart';

/// Layer 3. The 15 base styles of [KezinTypeScale] as a Material
/// `TextTheme`, colored with `onSurface` of the scheme.
abstract final class KezinTextTheme {
  static TextTheme fromScheme(ColorScheme scheme) => const TextTheme(
    displayLarge: KezinTypeScale.displayLarge,
    displayMedium: KezinTypeScale.displayMedium,
    displaySmall: KezinTypeScale.displaySmall,
    headlineLarge: KezinTypeScale.headlineLarge,
    headlineMedium: KezinTypeScale.headlineMedium,
    headlineSmall: KezinTypeScale.headlineSmall,
    titleLarge: KezinTypeScale.titleLarge,
    titleMedium: KezinTypeScale.titleMedium,
    titleSmall: KezinTypeScale.titleSmall,
    bodyLarge: KezinTypeScale.bodyLarge,
    bodyMedium: KezinTypeScale.bodyMedium,
    bodySmall: KezinTypeScale.bodySmall,
    labelLarge: KezinTypeScale.labelLarge,
    labelMedium: KezinTypeScale.labelMedium,
    labelSmall: KezinTypeScale.labelSmall,
  ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
}
