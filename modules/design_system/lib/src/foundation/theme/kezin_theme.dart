import 'package:design_system/src/foundation/theme/extensions/kezin_brand_colors.dart';
import 'package:design_system/src/foundation/theme/extensions/kezin_elevations.dart';
import 'package:design_system/src/foundation/theme/extensions/kezin_emphasized_text_theme.dart';
import 'package:design_system/src/foundation/theme/kezin_color_scheme.dart';
import 'package:design_system/src/foundation/theme/kezin_component_themes.dart';
import 'package:design_system/src/foundation/theme/kezin_text_theme.dart';
import 'package:design_system/src/foundation/tokens/kezin_palette.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_type_scale.dart';
import 'package:material_ui/material_ui.dart';

/// Layer 3. The design-system Material theme; apps use only [light] and [dark].
abstract final class KezinTheme {
  static final ThemeData _light = fromPalette(
    KezinPalette.light,
    Brightness.light,
  );
  static final ThemeData _dark = fromPalette(
    KezinPalette.dark,
    Brightness.dark,
  );

  /// The same instance on every call, so rebuilding an app does not
  /// restart the theme animation.
  static ThemeData light() => _light;

  static ThemeData dark() => _dark;

  /// Builds the whole theme from one palette, so a palette change reaches
  /// the scheme, the component themes and the extensions together.
  @visibleForTesting
  static ThemeData fromPalette(KezinPalette palette, Brightness brightness) {
    final scheme = KezinColorScheme.fromPalette(palette, brightness);
    final text = KezinTextTheme.fromScheme(scheme);
    final components = KezinComponentThemes(scheme, text);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: KezinTypeScale.fontFamily,
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: VisualDensity.standard,
      extensions: [
        KezinBrandColors.fromPalette(palette),
        KezinEmphasizedTextTheme.fromPalette(palette),
        KezinElevations.fromPalette(palette),
      ],
      appBarTheme: components.appBar,
      bottomSheetTheme: components.bottomSheet,
      cardTheme: components.card,
      checkboxTheme: components.checkbox,
      chipTheme: components.chip,
      dataTableTheme: components.dataTable,
      dialogTheme: components.dialog,
      dividerTheme: components.divider,
      elevatedButtonTheme: components.elevatedButton,
      filledButtonTheme: components.filledButton,
      iconButtonTheme: components.iconButton,
      iconTheme: IconThemeData(color: scheme.onSurface, size: KezinSize.icon),
      inputDecorationTheme: components.inputDecoration,
      listTileTheme: components.listTile,
      menuTheme: components.menu,
      navigationBarTheme: components.navigationBar,
      navigationRailTheme: components.navigationRail,
      outlinedButtonTheme: components.outlinedButton,
      pageTransitionsTheme: components.pageTransitions,
      popupMenuTheme: components.popupMenu,
      progressIndicatorTheme: components.progressIndicator,
      radioTheme: components.radio,
      snackBarTheme: components.snackBar,
      switchTheme: components.switchTheme,
      textButtonTheme: components.textButton,
      tooltipTheme: components.tooltip,
    );
  }
}
