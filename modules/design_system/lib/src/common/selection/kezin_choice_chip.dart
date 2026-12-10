import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/common/selection/internal/kezin_chip_frame.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Chip/Choice`: one choice of a set that always keeps one
/// selection, for example the sort order.
///
/// Unselected is outlined with a `Primary` label; selected is
/// `Secondary Container` with a check icon, so the state is never shown by
/// color alone. A tap, Space or Enter on an unselected chip calls
/// [onSelected]; a repeated tap on the selected chip keeps the selection
/// and calls nothing.
class KezinChoiceChip extends StatelessWidget {
  const KezinChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.enabled = true,
    this.onReselected,
    this.semanticLabel,
    super.key,
  }) : assert(label != '', 'A chip needs a label');

  /// Figma `Label`.
  final String label;

  /// Figma `Selection`.
  final bool selected;

  /// The chip asks to become the selection of its set.
  final VoidCallback onSelected;

  /// Figma `Availability`.
  final bool enabled;

  /// A repeated tap on the selected chip, for a choice that opens its own
  /// editor (for example own dates that reopen the range picker); null
  /// keeps the repeated tap a no-op.
  final VoidCallback? onReselected;

  /// What a screen reader says instead of [label], for a short code such
  /// as `S1`; null reads [label].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final disabledContent = scheme.onSurface.withValues(
      alpha: KezinState.disabledContent,
    );
    final KezinActionStyle style;
    if (!enabled) {
      style = KezinActionStyle(
        background: selected
            ? scheme.onSurface.withValues(alpha: KezinState.disabledContainer)
            : null,
        border: selected
            ? null
            : BorderSide(
                color: scheme.outlineVariant,
                // The token decides the width, not Flutter's default.
                // ignore: avoid_redundant_argument_values
                width: KezinSize.strokeDefault,
              ),
        content: disabledContent,
        stateLayer: scheme.onSurface,
        focusRing: scheme.primary,
      );
    } else {
      final content = selected ? scheme.onSecondaryContainer : scheme.primary;
      style = KezinActionStyle(
        background: selected ? scheme.secondaryContainer : null,
        border: BorderSide(
          color: scheme.outline,
          // The token decides the width, not Flutter's default.
          // ignore: avoid_redundant_argument_values
          width: KezinSize.strokeDefault,
        ),
        content: content,
        stateLayer: content,
        focusRing: scheme.primary,
      );
    }
    return KezinChipFrame(
      style: style,
      label: label,
      semanticLabel: semanticLabel,
      enabled: enabled,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      // The selected chip keeps a no-op handler so it stays focusable,
      // hoverable and announced as enabled: it is still part of the set,
      // only a repeated tap must not change anything.
      onTap: enabled ? (selected ? (onReselected ?? () {}) : onSelected) : null,
      leading: selected ? const KezinIcon(KezinIcons.check) : null,
    );
  }
}
