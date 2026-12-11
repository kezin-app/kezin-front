import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The content of a moderation table cell that holds two related values:
/// the [primary] one (`body/medium`) over the [secondary] one
/// (`label/small`, `On Surface Variant`), so the tables need fewer columns.
/// Both wrap and are never cut.
class KezinTwoLineCell extends StatelessWidget {
  const KezinTwoLineCell({
    required this.primary,
    required this.secondary,
    this.emphasized = false,
    this.isAlert = false,
    super.key,
  });

  final String primary;
  final String secondary;

  /// Draws [primary] in the emphasized weight (the name of the row).
  final bool emphasized;

  /// Draws [primary] in the error colour; another cell of the row must say
  /// why in words.
  final bool isAlert;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing2,
      children: [
        Text(
          primary,
          style:
              (emphasized
                      ? context.kezinTextEmphasized.bodyMedium
                      : text.bodyMedium)
                  ?.copyWith(color: isAlert ? scheme.error : scheme.onSurface),
        ),
        Text(
          secondary,
          style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
