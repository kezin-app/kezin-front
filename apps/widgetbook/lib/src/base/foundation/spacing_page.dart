import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/base/foundation/foundation_page.dart';
import 'package:kezin_widgetbook/src/base/foundation/token_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The 12 steps of the Figma collection `Kezin — Spacing`.
class SpacingPage extends StatelessWidget {
  const SpacingPage({super.key});

  static const String name = 'Spacing';
  static const String _source = 'Figma collection Kezin — Spacing';

  static const List<(String, double)> _tokens = [
    ('spacing/0', KezinSpacing.spacing0),
    ('spacing/2', KezinSpacing.spacing2),
    ('spacing/4', KezinSpacing.spacing4),
    ('spacing/8', KezinSpacing.spacing8),
    ('spacing/12', KezinSpacing.spacing12),
    ('spacing/16', KezinSpacing.spacing16),
    ('spacing/20', KezinSpacing.spacing20),
    ('spacing/24', KezinSpacing.spacing24),
    ('spacing/32', KezinSpacing.spacing32),
    ('spacing/40', KezinSpacing.spacing40),
    ('spacing/48', KezinSpacing.spacing48),
    ('spacing/64', KezinSpacing.spacing64),
  ];

  @override
  Widget build(BuildContext context) => FoundationPage(
    heading: name,
    source: _source,
    tiles: [
      for (final (figmaName, value) in _tokens)
        TokenTile(
          figmaName: figmaName,
          value: '${formatTokenNumber(value)} dp',
          leading: _Bar(value),
        ),
    ],
  );
}

/// A bar as wide as the spacing, in a slot as wide as the largest step so
/// the texts of all rows line up.
class _Bar extends StatelessWidget {
  const _Bar(this.width);

  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: KezinSpacing.spacing64,
    height: KezinSpacing.spacing24,
    child: Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: width,
        height: KezinSpacing.spacing24,
        child: ColoredBox(color: context.kezinBrand.brand),
      ),
    ),
  );
}
