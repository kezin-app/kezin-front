import 'dart:ui' show SemanticsRole;

import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/common/display/kezin_badge.dart';
import 'package:design_system/src/common/navigation/kezin_tab.dart';
import 'package:design_system/src/common/navigation/kezin_tabs.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Tabs/Item` (Primary) and `Shared/Tabs/Filled/Item` (Filled):
/// icon, label and badge in a 48 high row with the Figma state layer,
/// focus ring and, for a selected Primary tab, the 2 dp bottom indicator.
///
/// [hug] sizes the tab to its content (Scrollable layout); otherwise it
/// fills the width it gets and ellipsizes the label, drops the icon when
/// the label would get less than `KezinSize.tabLabelMinWidth`, and when
/// even the label and a full badge do not fit (five tabs with badges at
/// 320) lets them share the room with the badge clipped. The badge's
/// meaning joins the tab's accessible label.
///
/// [navigation] draws the same item as a navigation link
/// (`KezinNavigationTab`): link semantics with the selected state
/// (`aria-current` on the web) instead of a tab of a tab bar.
class KezinTabItem extends StatelessWidget {
  const KezinTabItem({
    required this.tab,
    required this.appearance,
    required this.selected,
    required this.enabled,
    required this.hug,
    required this.focusNode,
    required this.onTap,
    this.navigation = false,
    super.key,
  });

  final KezinTab tab;
  final KezinTabsAppearance appearance;
  final bool selected;
  final bool enabled;
  final bool hug;
  final FocusNode? focusNode;
  final VoidCallback onTap;
  final bool navigation;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final filled = appearance == KezinTabsAppearance.filled;
    final KezinActionStyle style;
    if (filled) {
      final base = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
      style = KezinActionStyle(
        background: selected ? scheme.primary : null,
        content: enabled
            ? base
            : base.withValues(alpha: KezinState.disabledContent),
        stateLayer: selected ? scheme.onPrimary : scheme.onSurface,
        focusRing: selected ? scheme.onPrimary : scheme.primary,
      );
    } else {
      final base = selected ? scheme.primary : scheme.onSurfaceVariant;
      style = KezinActionStyle(
        content: enabled
            ? base
            : scheme.onSurface.withValues(alpha: KezinState.disabledContent),
        stateLayer: scheme.onSurface,
        focusRing: scheme.primary,
      );
    }
    final icon = tab.icon;
    final badge = tab.badge;
    final label = Text(
      tab.label,
      maxLines: 1,
      overflow: hug ? null : TextOverflow.ellipsis,
      softWrap: !hug,
      textAlign: TextAlign.center,
      style: context.kezinText.labelLarge?.copyWith(color: style.content),
    );
    final frame = KezinActionFrame(
      style: style,
      shape: filled ? KezinShape.shapeSmall : KezinShape.shapeNone,
      enabled: enabled,
      onTap: onTap,
      selected: selected,
      inMutuallyExclusiveGroup: !navigation,
      isLink: navigation,
      focusNode: focusNode,
      role: navigation ? SemanticsRole.none : SemanticsRole.tab,
      minSize: const Size(0, KezinSize.buttonMedium),
      padding: EdgeInsets.symmetric(
        horizontal: filled ? KezinSpacing.spacing8 : KezinSpacing.spacing16,
        vertical: KezinSpacing.spacing12,
      ),
      child: _TabContent(
        icon: icon,
        label: label,
        badge: badge != null && badge.isVisible ? badge : null,
        hug: hug,
      ),
    );
    if (filled || !selected) return frame;
    final indicator = scheme.primary;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        frame,
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 0,
          height: KezinSize.tabIndicator,
          child: IgnorePointer(
            child: ColoredBox(
              color: enabled
                  ? indicator
                  : indicator.withValues(alpha: KezinState.disabledContent),
            ),
          ),
        ),
      ],
    );
  }
}

/// Icon, label and badge of one tab, gap 8.
class _TabContent extends StatelessWidget {
  const _TabContent({
    required this.icon,
    required this.label,
    required this.badge,
    required this.hug,
  });

  final KezinIcons? icon;
  final Widget label;
  final KezinBadge? badge;
  final bool hug;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final badge = this.badge;
    if (hug) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            KezinIcon(icon),
            const SizedBox(width: KezinSpacing.spacing8),
          ],
          label,
          if (badge != null) ...[
            const SizedBox(width: KezinSpacing.spacing8),
            badge,
          ],
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final badgeRoom = badge == null
            ? 0
            : KezinSpacing.spacing8 + KezinSize.tabBadgeMaxWidth;
        final showIcon =
            icon != null &&
            width >=
                KezinSize.icon +
                    KezinSpacing.spacing8 +
                    KezinSize.tabLabelMinWidth +
                    badgeRoom;
        // Too narrow for the label and a full badge: label and badge share
        // the room and the badge is clipped rather than overflowing.
        final tight =
            badge != null && width < KezinSize.tabLabelMinWidth + badgeRoom;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showIcon) ...[
              KezinIcon(icon),
              const SizedBox(width: KezinSpacing.spacing8),
            ],
            Flexible(child: label),
            if (badge != null) ...[
              const SizedBox(width: KezinSpacing.spacing8),
              if (tight)
                Flexible(
                  child: ConstraintsTransformBox(
                    constraintsTransform:
                        ConstraintsTransformBox.widthUnconstrained,
                    alignment: AlignmentDirectional.centerStart,
                    clipBehavior: Clip.hardEdge,
                    child: badge,
                  ),
                )
              else
                badge,
            ],
          ],
        );
      },
    );
  }
}
