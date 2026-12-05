import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/common/selection/internal/kezin_chip_frame.dart';
import 'package:design_system/src/common/selection/internal/kezin_remove_hit_area.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Chip/Input`: an entered or chosen value that can be removed,
/// for example an interest in the profile or a recipient.
///
/// Filled `Surface Container High` without a stroke. The trailing remove
/// target (named "Remove {label}") has a 48 × 48 hit area from the glyph
/// outward, never over the label, and calls [onRemoved]; so do Backspace
/// and Delete while the chip or its remove target has focus. A tap on the
/// remove target never fires [onPressed]. While removable, the chip body
/// stays focusable even without [onPressed]. Disabled hides the removal.
class KezinInputChip extends StatefulWidget {
  const KezinInputChip({
    required this.label,
    required this.onRemoved,
    this.onPressed,
    this.enabled = true,
    super.key,
  }) : assert(label != '', 'A chip needs a label');

  /// Figma `Label`.
  final String label;

  /// Null is `Show Remove=false`.
  final VoidCallback? onRemoved;

  /// Tap on the chip body, for example to edit the value.
  final VoidCallback? onPressed;

  /// Figma `Availability`.
  final bool enabled;

  @override
  State<KezinInputChip> createState() => _KezinInputChipState();
}

class _KezinInputChipState extends State<KezinInputChip> {
  final _removeKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final enabled = widget.enabled;
    final label = widget.label;
    final onRemoved = enabled ? widget.onRemoved : null;
    final VoidCallback? onTap;
    if (!enabled) {
      onTap = null;
    } else {
      // A removable chip without onPressed keeps a no-op tap so the body
      // can take focus and receive Backspace / Delete.
      onTap = widget.onPressed ?? (onRemoved == null ? null : () {});
    }
    final Widget chip = KezinChipFrame(
      style: KezinActionStyle(
        background: scheme.surfaceContainerHigh,
        content: enabled
            ? scheme.onSurface
            : scheme.onSurface.withValues(alpha: KezinState.disabledContent),
        stateLayer: scheme.onSurface,
        focusRing: scheme.primary,
      ),
      label: label,
      enabled: enabled,
      onTap: onTap,
      trailing: onRemoved == null
          ? null
          : _RemoveTarget(
              key: _removeKey,
              label: label,
              onRemoved: onRemoved,
            ),
    );
    if (onRemoved == null) return chip;
    return KezinRemoveHitArea(
      targetKey: _removeKey,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.backspace): onRemoved,
          const SingleActivator(LogicalKeyboardKey.delete): onRemoved,
        },
        child: chip,
      ),
    );
  }
}

/// Figma `Trailing Icon`: the `Close` glyph in `On Surface Variant`, its
/// own focusable target; `KezinRemoveHitArea` gives it 48 × 48.
class _RemoveTarget extends StatelessWidget {
  const _RemoveTarget({
    required this.label,
    required this.onRemoved,
    super.key,
  });

  final String label;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    return KezinActionFrame(
      style: KezinActionStyle(
        content: scheme.onSurfaceVariant,
        stateLayer: scheme.onSurfaceVariant,
        focusRing: scheme.primary,
      ),
      shape: KezinShape.shapeFull,
      enabled: true,
      onTap: onRemoved,
      semanticLabel: context.designL10n.chipRemove(label),
      // KezinRemoveHitArea routes taps in the 48 × 48 area; here it only
      // sets the semantics bounds to that same area, which starts at the
      // glyph and never reaches over the label.
      touchTargetAlignment: AlignmentDirectional.centerStart,
      touchTargetWidensHitTest: false,
      child: const KezinIcon(KezinIcons.close),
    );
  }
}
