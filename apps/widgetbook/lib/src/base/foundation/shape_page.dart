import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/base/foundation/foundation_page.dart';
import 'package:kezin_widgetbook/src/base/foundation/token_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The 10 corners of the Figma collection `Shape/Corner/*`.
class ShapePage extends StatelessWidget {
  const ShapePage({super.key});

  static const String name = 'Shape';
  static const String _source = 'Figma collection Shape · Corner/*';

  static const List<(String, double, ShapeBorder)> _tokens = [
    ('Shape/Corner/None', KezinShape.none, KezinShape.shapeNone),
    (
      'Shape/Corner/Extra-small',
      KezinShape.extraSmall,
      KezinShape.shapeExtraSmall,
    ),
    ('Shape/Corner/Small', KezinShape.small, KezinShape.shapeSmall),
    ('Shape/Corner/Medium', KezinShape.medium, KezinShape.shapeMedium),
    ('Shape/Corner/Large', KezinShape.large, KezinShape.shapeLarge),
    (
      'Shape/Corner/Large-increased',
      KezinShape.largeIncreased,
      KezinShape.shapeLargeIncreased,
    ),
    (
      'Shape/Corner/Extra-large',
      KezinShape.extraLarge,
      KezinShape.shapeExtraLarge,
    ),
    (
      'Shape/Corner/Extra-large-increased',
      KezinShape.extraLargeIncreased,
      KezinShape.shapeExtraLargeIncreased,
    ),
    (
      'Shape/Corner/Extra-extra-large',
      KezinShape.extraExtraLarge,
      KezinShape.shapeExtraExtraLarge,
    ),
    ('Shape/Corner/Full', KezinShape.full, KezinShape.shapeFull),
  ];

  @override
  Widget build(BuildContext context) => FoundationPage(
    heading: name,
    source: _source,
    tiles: [
      for (final (figmaName, value, shape) in _tokens)
        TokenTile(
          figmaName: figmaName,
          value: '${formatTokenNumber(value)} dp',
          leading: SizedBox(
            width: KezinSpacing.spacing64 + KezinSpacing.spacing64,
            height: KezinSpacing.spacing64 + KezinSpacing.spacing32,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: context.kezinColors.primaryContainer,
                shape: shape,
              ),
            ),
          ),
        ),
    ],
  );
}
