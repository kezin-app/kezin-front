import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/base/foundation/foundation_page.dart';
import 'package:kezin_widgetbook/src/base/foundation/token_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The 49 Figma `Schemes/*` roles and the Kezin brand pair, in the colors of
/// the active theme.
class PalettePage extends StatelessWidget {
  const PalettePage({super.key});

  static const String name = 'Palette';
  static const String _source = 'Figma collection M3 · Schemes/*';

  static final List<(String, Color Function(BuildContext))> _tokens = [
    ('Schemes/Primary', (c) => c.kezinColors.primary),
    ('Schemes/On Primary', (c) => c.kezinColors.onPrimary),
    ('Schemes/Primary Container', (c) => c.kezinColors.primaryContainer),
    ('Schemes/On Primary Container', (c) => c.kezinColors.onPrimaryContainer),
    ('Schemes/Secondary', (c) => c.kezinColors.secondary),
    ('Schemes/On Secondary', (c) => c.kezinColors.onSecondary),
    ('Schemes/Secondary Container', (c) => c.kezinColors.secondaryContainer),
    (
      'Schemes/On Secondary Container',
      (c) => c.kezinColors.onSecondaryContainer,
    ),
    ('Schemes/Tertiary', (c) => c.kezinColors.tertiary),
    ('Schemes/On Tertiary', (c) => c.kezinColors.onTertiary),
    ('Schemes/Tertiary Container', (c) => c.kezinColors.tertiaryContainer),
    ('Schemes/On Tertiary Container', (c) => c.kezinColors.onTertiaryContainer),
    ('Schemes/Error', (c) => c.kezinColors.error),
    ('Schemes/On Error', (c) => c.kezinColors.onError),
    ('Schemes/Error Container', (c) => c.kezinColors.errorContainer),
    ('Schemes/On Error Container', (c) => c.kezinColors.onErrorContainer),
    // Material deprecated the next two roles and Surface Variant, so the
    // scheme does not carry them; they are read from the palette.
    ('Schemes/Background', (c) => _palette(c).background),
    ('Schemes/On Background', (c) => _palette(c).onBackground),
    ('Schemes/Surface', (c) => c.kezinColors.surface),
    ('Schemes/On Surface', (c) => c.kezinColors.onSurface),
    ('Schemes/Surface Variant', (c) => _palette(c).surfaceVariant),
    ('Schemes/On Surface Variant', (c) => c.kezinColors.onSurfaceVariant),
    ('Schemes/Outline', (c) => c.kezinColors.outline),
    ('Schemes/Outline Variant', (c) => c.kezinColors.outlineVariant),
    ('Schemes/Inverse Surface', (c) => c.kezinColors.inverseSurface),
    ('Schemes/Inverse On Surface', (c) => c.kezinColors.onInverseSurface),
    ('Schemes/Inverse Primary', (c) => c.kezinColors.inversePrimary),
    ('Schemes/Surface Tint', (c) => c.kezinColors.surfaceTint),
    ('Schemes/Shadow', (c) => c.kezinColors.shadow),
    ('Schemes/Scrim', (c) => c.kezinColors.scrim),
    ('Schemes/Surface Dim', (c) => c.kezinColors.surfaceDim),
    ('Schemes/Surface Bright', (c) => c.kezinColors.surfaceBright),
    (
      'Schemes/Surface Container Lowest',
      (c) => c.kezinColors.surfaceContainerLowest,
    ),
    ('Schemes/Surface Container Low', (c) => c.kezinColors.surfaceContainerLow),
    ('Schemes/Surface Container', (c) => c.kezinColors.surfaceContainer),
    (
      'Schemes/Surface Container High',
      (c) => c.kezinColors.surfaceContainerHigh,
    ),
    (
      'Schemes/Surface Container Highest',
      (c) => c.kezinColors.surfaceContainerHighest,
    ),
    ('Schemes/Primary Fixed', (c) => c.kezinColors.primaryFixed),
    ('Schemes/Primary Fixed Dim', (c) => c.kezinColors.primaryFixedDim),
    ('Schemes/On Primary Fixed', (c) => c.kezinColors.onPrimaryFixed),
    (
      'Schemes/On Primary Fixed Variant',
      (c) => c.kezinColors.onPrimaryFixedVariant,
    ),
    ('Schemes/Secondary Fixed', (c) => c.kezinColors.secondaryFixed),
    ('Schemes/Secondary Fixed Dim', (c) => c.kezinColors.secondaryFixedDim),
    ('Schemes/On Secondary Fixed', (c) => c.kezinColors.onSecondaryFixed),
    (
      'Schemes/On Secondary Fixed Variant',
      (c) => c.kezinColors.onSecondaryFixedVariant,
    ),
    ('Schemes/Tertiary Fixed', (c) => c.kezinColors.tertiaryFixed),
    ('Schemes/Tertiary Fixed Dim', (c) => c.kezinColors.tertiaryFixedDim),
    ('Schemes/On Tertiary Fixed', (c) => c.kezinColors.onTertiaryFixed),
    (
      'Schemes/On Tertiary Fixed Variant',
      (c) => c.kezinColors.onTertiaryFixedVariant,
    ),
    ('Schemes/Brand', (c) => c.kezinBrand.brand),
    ('Schemes/On Brand', (c) => c.kezinBrand.onBrand),
  ];

  static KezinPalette _palette(BuildContext context) =>
      context.kezinColors.brightness == Brightness.dark
      ? KezinPalette.dark
      : KezinPalette.light;

  static String _hex(Color color) {
    final rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) => FoundationPage(
    heading: name,
    source: _source,
    tiles: [
      for (final (figmaName, read) in _tokens)
        TokenTile(
          figmaName: figmaName,
          value: _hex(read(context)),
          leading: _Swatch(read(context)),
        ),
    ],
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: KezinSpacing.spacing64,
    height: KezinSpacing.spacing48,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: KezinShape.radiusSmall,
        border: Border.all(
          color: context.kezinColors.outlineVariant,
          // Stated on purpose: the outline is a token, not a default.
          // ignore: avoid_redundant_argument_values
          width: KezinSize.strokeDefault,
        ),
      ),
    ),
  );
}
