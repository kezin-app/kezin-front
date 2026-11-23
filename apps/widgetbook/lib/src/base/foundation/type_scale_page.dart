import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/base/foundation/foundation_page.dart';
import 'package:kezin_widgetbook/src/base/foundation/token_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The 15 base and 15 emphasized Figma `M3/*` text styles of the active
/// theme.
class TypeScalePage extends StatelessWidget {
  const TypeScalePage({super.key});

  static const String name = 'Type scale';
  static const String _source =
      'Figma text styles M3/* · size / line height · weight';
  static const String _sample = 'Meet people offline in Almaty';

  // The fallbacks only satisfy the nullable `TextTheme` slots; `KezinTheme`
  // fills every slot.
  static final List<(String, TextStyle Function(BuildContext))> _tokens = [
    (
      'M3/display/large',
      (c) => c.kezinText.displayLarge ?? KezinTypeScale.displayLarge,
    ),
    (
      'M3/display/medium',
      (c) => c.kezinText.displayMedium ?? KezinTypeScale.displayMedium,
    ),
    (
      'M3/display/small',
      (c) => c.kezinText.displaySmall ?? KezinTypeScale.displaySmall,
    ),
    (
      'M3/headline/large',
      (c) => c.kezinText.headlineLarge ?? KezinTypeScale.headlineLarge,
    ),
    (
      'M3/headline/medium',
      (c) => c.kezinText.headlineMedium ?? KezinTypeScale.headlineMedium,
    ),
    (
      'M3/headline/small',
      (c) => c.kezinText.headlineSmall ?? KezinTypeScale.headlineSmall,
    ),
    (
      'M3/title/large',
      (c) => c.kezinText.titleLarge ?? KezinTypeScale.titleLarge,
    ),
    (
      'M3/title/medium',
      (c) => c.kezinText.titleMedium ?? KezinTypeScale.titleMedium,
    ),
    (
      'M3/title/small',
      (c) => c.kezinText.titleSmall ?? KezinTypeScale.titleSmall,
    ),
    (
      'M3/label/large',
      (c) => c.kezinText.labelLarge ?? KezinTypeScale.labelLarge,
    ),
    (
      'M3/label/medium',
      (c) => c.kezinText.labelMedium ?? KezinTypeScale.labelMedium,
    ),
    (
      'M3/label/small',
      (c) => c.kezinText.labelSmall ?? KezinTypeScale.labelSmall,
    ),
    (
      'M3/body/large',
      (c) => c.kezinText.bodyLarge ?? KezinTypeScale.bodyLarge,
    ),
    (
      'M3/body/medium',
      (c) => c.kezinText.bodyMedium ?? KezinTypeScale.bodyMedium,
    ),
    (
      'M3/body/small',
      (c) => c.kezinText.bodySmall ?? KezinTypeScale.bodySmall,
    ),
    ('M3/display/large-emphasized', (c) => c.kezinTextEmphasized.displayLarge),
    (
      'M3/display/medium-emphasized',
      (c) => c.kezinTextEmphasized.displayMedium,
    ),
    ('M3/display/small-emphasized', (c) => c.kezinTextEmphasized.displaySmall),
    (
      'M3/headline/large-emphasized',
      (c) => c.kezinTextEmphasized.headlineLarge,
    ),
    (
      'M3/headline/medium-emphasized',
      (c) => c.kezinTextEmphasized.headlineMedium,
    ),
    (
      'M3/headline/small-emphasized',
      (c) => c.kezinTextEmphasized.headlineSmall,
    ),
    ('M3/title/large-emphasized', (c) => c.kezinTextEmphasized.titleLarge),
    ('M3/title/medium-emphasized', (c) => c.kezinTextEmphasized.titleMedium),
    ('M3/title/small-emphasized', (c) => c.kezinTextEmphasized.titleSmall),
    ('M3/label/large-emphasized', (c) => c.kezinTextEmphasized.labelLarge),
    ('M3/label/medium-emphasized', (c) => c.kezinTextEmphasized.labelMedium),
    ('M3/label/small-emphasized', (c) => c.kezinTextEmphasized.labelSmall),
    ('M3/body/large-emphasized', (c) => c.kezinTextEmphasized.bodyLarge),
    ('M3/body/medium-emphasized', (c) => c.kezinTextEmphasized.bodyMedium),
    ('M3/body/small-emphasized', (c) => c.kezinTextEmphasized.bodySmall),
  ];

  /// `57/64 · 400`: font size, line height in dp and weight.
  static String _describe(TextStyle style) {
    final size = style.fontSize ?? 0;
    final lineHeight = size * (style.height ?? 1);
    final weight = style.fontWeight?.value ?? 0;
    return '${formatTokenNumber(size)}/'
        '${formatTokenNumber(lineHeight.roundToDouble())} · $weight';
  }

  @override
  Widget build(BuildContext context) => FoundationPage(
    heading: name,
    source: _source,
    tiles: [
      for (final (figmaName, read) in _tokens)
        TokenTile(
          figmaName: figmaName,
          value: _describe(read(context)),
          sample: Text(_sample, style: read(context)),
        ),
    ],
  );
}
