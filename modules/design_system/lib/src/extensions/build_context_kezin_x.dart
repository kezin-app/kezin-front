import 'package:design_system/src/assets/kezin_assets.dart';
import 'package:design_system/src/theme/extensions/kezin_brand_colors.dart';
import 'package:design_system/src/theme/extensions/kezin_elevations.dart';
import 'package:design_system/src/theme/extensions/kezin_emphasized_text_theme.dart';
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

  T _kezinExtension<T extends ThemeExtension<T>>(String name) =>
      Theme.of(this).extension<T>() ??
      (throw StateError(
        '$name is not registered in ThemeData.extensions; '
        'build the app theme with KezinTheme.light() or KezinTheme.dark().',
      ));
}
