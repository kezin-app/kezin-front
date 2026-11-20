import 'package:design_system/src/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/tokens/kezin_shape.dart';
import 'package:design_system/src/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Bulk Actions` of `Desktop/Table` with a selection: padding 8 · 16,
/// gap 8, Corner/Small on `Secondary Container`; the [label] fills
/// (`label/large` `On Secondary Container`, a live region) and the
/// [actions] (`Shared/Button/Outlined` Small) wrap at the end when narrow.
class KezinTableBulkBar extends StatelessWidget {
  const KezinTableBulkBar({
    required this.label,
    required this.actions,
    super.key,
  });

  final String label;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KezinSpacing.spacing16,
        vertical: KezinSpacing.spacing8,
      ),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: KezinShape.radiusSmall,
      ),
      child: Row(
        spacing: KezinSpacing.spacing8,
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                label,
                style: context.kezinText.labelLarge?.copyWith(
                  color: scheme.onSecondaryContainer,
                ),
              ),
            ),
          ),
          if (actions.isNotEmpty)
            Flexible(
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: KezinSpacing.spacing8,
                runSpacing: KezinSpacing.spacing8,
                children: actions,
              ),
            ),
        ],
      ),
    );
  }
}
