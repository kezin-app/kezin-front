import 'package:design_system/src/desktop/data/kezin_table_column.dart';
import 'package:design_system/src/desktop/internal/kezin_interaction_frame.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// One column header of `Desktop/Table`: padding 4 · 16, gap 8, the label
/// in `label/large` `On Surface` (one line, ellipsis). A sortable header
/// ([onSort]) is a button with a hover layer and the focus ring; the
/// sorted one ([ascending] not null) shows `Expand Less` (ascending) or
/// `Expand More` (descending) and announces the order.
class KezinTableHeaderCell extends StatelessWidget {
  const KezinTableHeaderCell({
    required this.label,
    required this.width,
    required this.alignment,
    this.onSort,
    this.ascending,
    super.key,
  });

  final String label;
  final double width;
  final KezinTableAlignment alignment;
  final VoidCallback? onSort;

  /// Sort order of a sorted column; null when the column is not sorted.
  final bool? ascending;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final l10n = context.designL10n;
    final ascending = this.ascending;
    final order = switch (ascending) {
      true => l10n.tableSortedAscending,
      false => l10n.tableSortedDescending,
      null => null,
    };
    final ring = context.kezinElevations.focusIndicator.copyWith(
      color: scheme.primary,
    );

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: KezinSpacing.spacing8,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
            style: context.kezinText.labelLarge?.copyWith(
              color: scheme.onSurface,
            ),
          ),
        ),
        if (ascending != null)
          KezinIcon(
            ascending ? KezinIcons.expandLess : KezinIcons.expandMore,
            size: KezinSize.iconSmall,
            color: scheme.onSurface,
          ),
      ],
    );

    return SizedBox(
      width: width,
      child: Semantics(
        container: true,
        button: onSort != null,
        value: order,
        child: KezinInteractionFrame(
          onTap: onSort,
          builder: (context, states) => Container(
            constraints: const BoxConstraints(
              minHeight: KezinSize.tableHeaderRow,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: KezinSpacing.spacing16,
              vertical: KezinSpacing.spacing4,
            ),
            alignment: alignment.alignment,
            decoration: BoxDecoration(
              color: states.contains(WidgetState.pressed)
                  ? scheme.onSurface.withValues(alpha: KezinState.pressed)
                  : states.contains(WidgetState.hovered)
                  ? scheme.onSurface.withValues(alpha: KezinState.hover)
                  : null,
            ),
            foregroundDecoration: states.contains(WidgetState.focused)
                ? BoxDecoration(border: Border.fromBorderSide(ring))
                : null,
            child: content,
          ),
        ),
      ),
    );
  }
}
