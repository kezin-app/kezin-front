import 'package:design_system/src/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/display/kezin_badge.dart';
import 'package:design_system/src/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/icons/kezin_icon.dart';
import 'package:design_system/src/icons/kezin_icons.dart';
import 'package:design_system/src/navigation/internal/kezin_vertical_navigation_item.dart';
import 'package:design_system/src/tokens/kezin_shape.dart';
import 'package:design_system/src/tokens/kezin_size.dart';
import 'package:design_system/src/tokens/kezin_spacing.dart';
import 'package:design_system/src/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Layout` of `Shared/NavigationItem`.
enum KezinNavigationItemLayout {
  /// Icon above the label: navigation rail and mobile bottom navigation.
  vertical,

  /// Icon beside the label: desktop sidebar and drawer.
  horizontal,
}

/// `Shared/NavigationItem`: one destination of a navigation shell.
///
/// The selected item swaps [icon] (Figma `Outline Icon`) for
/// [selectedIcon] (`Filled Icon`). Horizontal: at least 48 high,
/// Corner/Medium, padding 8 · 12, icon 24, gap 12, label `label/large`
/// filling the row and a badge slot at the end; selected on
/// `Secondary Container`; without a width bound it takes the Figma 232.
/// Vertical: a 56 × 32 indicator holding the icon
/// and the badge, with the `label/medium` label below; the whole slot (at
/// least 80 wide) is the hit area. [onPressed] null is
/// `Availability=Disabled`. Screen readers get a button with the selected
/// state; the badge's meaning joins the label.
class KezinNavigationItem extends StatelessWidget {
  const KezinNavigationItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onPressed,
    this.layout = KezinNavigationItemLayout.horizontal,
    this.badge,
    this.focusNode,
    super.key,
  }) : assert(label != '', 'A navigation item needs a label');

  /// Figma `Label`.
  final String label;

  /// Figma `Outline Icon`, shown while not selected.
  final KezinIcons icon;

  /// Figma `Filled Icon`, shown while selected.
  final KezinIcons selectedIcon;

  /// Figma `Selection`.
  final bool selected;

  final VoidCallback? onPressed;

  final KezinNavigationItemLayout layout;

  /// Figma `Show Badge`: Figma draws a count on horizontal items and a dot
  /// on vertical ones.
  final KezinBadge? badge;

  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    if (layout == KezinNavigationItemLayout.vertical) {
      return KezinVerticalNavigationItem(
        label: label,
        icon: selected ? selectedIcon : icon,
        selected: selected,
        onPressed: onPressed,
        badge: this.badge,
        focusNode: focusNode,
      );
    }
    final scheme = context.kezinColors;
    final enabled = onPressed != null;
    final base = selected
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;
    final content = enabled
        ? base
        : base.withValues(alpha: KezinState.disabledContent);
    final badge = this.badge;
    return KezinFiniteWidth(
      fallback: KezinSize.navigationItemDefaultWidth,
      child: KezinActionFrame(
        style: KezinActionStyle(
          background: selected ? scheme.secondaryContainer : null,
          content: content,
          stateLayer: selected ? scheme.primary : scheme.onSurface,
          focusRing: scheme.primary,
        ),
        shape: KezinShape.shapeMedium,
        enabled: enabled,
        onTap: onPressed,
        selected: selected,
        focusNode: focusNode,
        minSize: const Size(0, KezinSize.buttonMedium),
        padding: const EdgeInsetsDirectional.fromSTEB(
          KezinSpacing.spacing12,
          KezinSpacing.spacing8,
          KezinSize.navigationItemBadgeInset,
          KezinSpacing.spacing8,
        ),
        child: Row(
          children: [
            KezinIcon(selected ? selectedIcon : icon),
            const SizedBox(width: KezinSpacing.spacing12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.kezinText.labelLarge?.copyWith(color: content),
              ),
            ),
            // Figma keeps the label 40 from the end; the badge sits 12 from
            // the end, so a wider count takes room from the label.
            ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth:
                    KezinSize.navigationItemEndInset -
                    KezinSize.navigationItemBadgeInset,
              ),
              child: badge == null || !badge.isVisible
                  ? null
                  : Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: KezinSpacing.spacing12,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        widthFactor: 1,
                        child: Opacity(
                          opacity: enabled
                              ? KezinState.opaque
                              : KezinState.disabledContent,
                          child: badge,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
