import 'package:design_system/src/common/lists/internal/kezin_list_row_frame.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// A row of a selection list (`Shared/Menu` Type=Selection without an
/// icon): at least 48 high, padding 8 · 12, Corner/Medium; the label in
/// `label/large`, `Primary` with a trailing `Check` while [selected]; an
/// optional `body/small` description.
///
/// [highlighted] is the row the keyboard points at in an editable field's
/// list (the focus stays in the text field): the focus state layer and
/// the 2 dp `Primary` ring, kept in view.
class KezinOptionRow extends StatefulWidget {
  const KezinOptionRow({
    required this.label,
    required this.selected,
    required this.onTap,
    this.description,
    this.enabled = true,
    this.highlighted = false,
    super.key,
  });

  final String label;
  final String? description;
  final bool selected;
  final bool enabled;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  State<KezinOptionRow> createState() => _KezinOptionRowState();
}

class _KezinOptionRowState extends State<KezinOptionRow> {
  @override
  void didUpdateWidget(KezinOptionRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.highlighted && !oldWidget.highlighted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Scrollable.ensureVisible(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final selected = widget.selected;
    final description = widget.description;
    final accent = selected ? scheme.primary : scheme.onSurface;

    final frame = KezinListRowFrame(
      shape: KezinShape.shapeMedium,
      padding: const EdgeInsets.symmetric(
        horizontal: KezinSpacing.spacing12,
        vertical: KezinSpacing.spacing8,
      ),
      minHeight: KezinSize.listItemCompact,
      stateLayer: selected ? scheme.primary : scheme.onSurface,
      focusRing: scheme.primary,
      enabled: widget.enabled,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      onTap: widget.onTap,
      child: Row(
        spacing: KezinSpacing.spacing12,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: KezinSpacing.spacing4,
              children: [
                Text(
                  widget.label,
                  style: text.labelLarge?.copyWith(color: accent),
                ),
                if (description != null)
                  Text(
                    description,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (selected) KezinIcon(KezinIcons.check, color: scheme.primary),
        ],
      ),
    );
    if (!widget.highlighted) return frame;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: scheme.onSurface.withValues(alpha: KezinState.focus),
        shape: KezinShape.shapeMedium,
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(
          shape: RoundedRectangleBorder(
            borderRadius: KezinShape.radiusMedium,
            side: context.kezinElevations.focusIndicator.copyWith(
              color: scheme.primary,
            ),
          ),
        ),
        child: frame,
      ),
    );
  }
}
