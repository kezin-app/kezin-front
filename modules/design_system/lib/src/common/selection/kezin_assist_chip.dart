import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/common/selection/internal/kezin_chip_frame.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Chip/Assist`: a contextual action next to content, for example
/// "Share" or "Add to calendar". Outlined, `Primary` label, optional
/// leading [icon] (decorative; the label is the accessible name).
class KezinAssistChip extends StatelessWidget {
  const KezinAssistChip({
    required this.label,
    required this.onPressed,
    this.icon,
    this.enabled = true,
    this.expanded,
    this.focusNode,
    super.key,
  }) : assert(label != '', 'A chip needs a label');

  /// Figma `Label`: a verb.
  final String label;

  final VoidCallback onPressed;

  /// Figma `Icon`; null is `Show Icon=false`.
  final KezinIcons? icon;

  /// Figma `Availability`.
  final bool enabled;

  /// For a chip that opens a list: whether the list is showing.
  final bool? expanded;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final icon = this.icon;
    return KezinChipFrame(
      style: KezinActionStyle(
        border: BorderSide(
          color: enabled ? scheme.outline : scheme.outlineVariant,
          // The token decides the width, not Flutter's default.
          // ignore: avoid_redundant_argument_values
          width: KezinSize.strokeDefault,
        ),
        content: enabled
            ? scheme.primary
            : scheme.onSurface.withValues(alpha: KezinState.disabledContent),
        stateLayer: scheme.primary,
        focusRing: scheme.primary,
      ),
      label: label,
      enabled: enabled,
      onTap: enabled ? onPressed : null,
      expanded: expanded,
      focusNode: focusNode,
      leading: icon == null ? null : KezinIcon(icon),
    );
  }
}
