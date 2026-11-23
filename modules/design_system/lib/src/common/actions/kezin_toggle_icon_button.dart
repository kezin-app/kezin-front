import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/ToggleIconButton`: an icon-only on/off control, fixed 48 × 48,
/// for example the bookmark of an event card.
///
/// The state is never shown by color alone: [unselectedIcon] and
/// [selectedIcon] are an Outline / Filled pair. A tap calls [onChanged]
/// with the opposite of [selected]; null [onChanged] is
/// `Availability=Disabled`.
class KezinToggleIconButton extends StatelessWidget {
  const KezinToggleIconButton({
    required this.selected,
    required this.unselectedIcon,
    required this.selectedIcon,
    required this.semanticLabel,
    required this.onChanged,
    super.key,
  }) : assert(semanticLabel != '', 'A toggle button needs an accessible name');

  /// Figma `Selection`.
  final bool selected;

  /// Figma `Unselected Icon`.
  final KezinIcons unselectedIcon;

  /// Figma `Selected Icon`.
  final KezinIcons selectedIcon;

  /// Localized accessible name, for example «Добавить в закладки».
  final String semanticLabel;

  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final onChanged = this.onChanged;
    final enabled = onChanged != null;
    final accent = selected ? scheme.primary : scheme.onSurfaceVariant;
    final Color content;
    if (enabled) {
      content = accent;
    } else {
      content = (selected ? scheme.onSurface : scheme.onSurfaceVariant)
          .withValues(alpha: KezinState.disabledContent);
    }

    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: KezinActionFrame(
        style: KezinActionStyle(
          content: content,
          stateLayer: accent,
          focusRing: scheme.primary,
        ),
        shape: KezinShape.shapeFull,
        enabled: enabled,
        toggled: selected,
        onTap: enabled ? () => onChanged(!selected) : null,
        semanticLabel: semanticLabel,
        minSize: const Size.square(KezinSize.touchTargetMobile),
        padding: const EdgeInsets.all(KezinSpacing.spacing12),
        child: KezinIcon(selected ? selectedIcon : unselectedIcon),
      ),
    );
  }
}
