import 'package:design_system/src/foundation/assets/kezin_assets.dart';
import 'package:design_system/src/foundation/theme/extensions/kezin_brand_colors.dart';
import 'package:design_system/src/foundation/theme/extensions/kezin_elevations.dart';
import 'package:design_system/src/foundation/theme/extensions/kezin_emphasized_text_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Layer 5. The only way widgets read theme-dependent values.
extension BuildContextKezinX on BuildContext {
  ColorScheme get kezinColors => Theme.of(this).colorScheme;

  KezinBrandColors get kezinBrand => _kezinExtension('KezinBrandColors');

  TextTheme get kezinText => Theme.of(this).textTheme;

  KezinEmphasizedTextTheme get kezinTextEmphasized =>
      _kezinExtension('KezinEmphasizedTextTheme');

  KezinElevations get kezinElevations => _kezinExtension('KezinElevations');

  KezinAssets get kezinAssets => const KezinAssets();

  /// Whether the platform asks for reduced motion
  /// (`MediaQuery.disableAnimations`): components then use
  /// `KezinMotion.durationReduced` or skip the motion.
  bool get kezinReduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(this) ?? false;

  T _kezinExtension<T extends ThemeExtension<T>>(String name) =>
      Theme.of(this).extension<T>() ??
      (throw StateError(
        '$name is not registered in ThemeData.extensions; '
        'build the app theme with KezinTheme.light() or KezinTheme.dark().',
      ));
}
