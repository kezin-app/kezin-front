import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Two values of a place in one table cell: the main one over a quieter
/// [secondary] one, so the table needs fewer columns.
class PlaceTwoLineCell extends StatelessWidget {
  const PlaceTwoLineCell({required this.primary, super.key, this.secondary});

  final String primary;
  final String? secondary;

  @override
  Widget build(BuildContext context) {
    final text = context.kezinText;
    final scheme = context.kezinColors;
    final secondary = this.secondary ?? '';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing2,
      children: [
        Text(
          primary,
          style: text.bodyMedium?.copyWith(color: scheme.onSurface),
        ),
        if (secondary.isNotEmpty)
          Text(
            secondary,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
      ],
    );
  }
}
