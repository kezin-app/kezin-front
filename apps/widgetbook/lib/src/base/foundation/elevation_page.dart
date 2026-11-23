import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/base/foundation/foundation_page.dart';
import 'package:kezin_widgetbook/src/base/foundation/token_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Figma effect styles `Kezin/Elevation/0`, `M3/Elevation Light|Dark/1–5`
/// and `Kezin/Focus/Indicator`, painted from the active theme.
class ElevationPage extends StatelessWidget {
  const ElevationPage({super.key});

  static const String name = 'Elevation';
  static const String _source =
      'Figma effect styles · y / blur / spread / shadow opacity';
  static const String _level0Name = 'Kezin/Elevation/0';
  static const String _lightStyles = 'M3/Elevation Light';
  static const String _darkStyles = 'M3/Elevation Dark';
  static const String _focusName = 'Kezin/Focus/Indicator';
  static const String _noShadow = 'none';

  static String _describe(List<KezinElevationShadow> shadows) => shadows.isEmpty
      ? _noShadow
      : shadows
            .map(
              (shadow) =>
                  '${formatTokenNumber(shadow.y)} / '
                  '${formatTokenNumber(shadow.blur)} / '
                  '${formatTokenNumber(shadow.spread)} / '
                  '${(shadow.opacity * 100).round()} %',
            )
            .join('  +  ');

  @override
  Widget build(BuildContext context) {
    final elevations = context.kezinElevations;
    final styles = context.kezinColors.brightness == Brightness.dark
        ? _darkStyles
        : _lightStyles;
    final levels = [
      (_level0Name, KezinElevation.level0, elevations.level0),
      ('$styles/1', KezinElevation.level1, elevations.level1),
      ('$styles/2', KezinElevation.level2, elevations.level2),
      ('$styles/3', KezinElevation.level3, elevations.level3),
      ('$styles/4', KezinElevation.level4, elevations.level4),
      ('$styles/5', KezinElevation.level5, elevations.level5),
    ];

    return FoundationPage(
      heading: name,
      source: _source,
      tiles: [
        for (final (figmaName, token, shadows) in levels)
          TokenTile(
            figmaName: figmaName,
            value: _describe(token),
            leading: _Surface(
              decoration: BoxDecoration(
                color: context.kezinColors.surfaceContainerLow,
                borderRadius: KezinShape.radiusMedium,
                boxShadow: shadows,
              ),
            ),
          ),
        TokenTile(
          figmaName: _focusName,
          value:
              '${formatTokenNumber(KezinFocus.width)} dp ring · '
              'offset ${formatTokenNumber(KezinFocus.offset)}',
          leading: _Surface(
            decoration: ShapeDecoration(
              color: context.kezinColors.surfaceContainerLow,
              shape: KezinShape.shapeMedium.copyWith(
                side: elevations.focusIndicator,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The box an effect style is painted on, with room for its shadow.
class _Surface extends StatelessWidget {
  const _Surface({required this.decoration});

  final Decoration decoration;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(KezinSpacing.spacing12),
    child: SizedBox(
      width: KezinSpacing.spacing64 + KezinSpacing.spacing64,
      height: KezinSpacing.spacing64,
      child: DecoratedBox(decoration: decoration),
    ),
  );
}
