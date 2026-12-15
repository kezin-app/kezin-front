import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_states.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/common/display/kezin_badge.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/NavigationItem` with `Layout=Vertical`: a column (padding 4 · 0,
/// gap 4) of the 56 × 32 `Indicator` and the `label/medium` label.
///
/// Built on [KezinActionFrame] with delegated states: the whole slot (at
/// least 80 × 48) takes taps, keyboard activation and focus, while the
/// state layer and the 2 dp `Primary` focus ring are drawn on the
/// indicator. Selected: icon `On Secondary Container`, label `On Surface`,
/// state layer `On Secondary Container`, no indicator fill (Figma).
/// Unselected: icon and label `On Surface Variant`, state layer `On
/// Surface`. Disabled content at 38 %. The badge's meaning is announced
/// after the label. A label of several words wraps to two lines; one word is
/// never broken, it shrinks to the width of the slot.
class KezinVerticalNavigationItem extends StatelessWidget {
  const KezinVerticalNavigationItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onPressed,
    required this.badge,
    required this.focusNode,
    super.key,
  });

  final String label;

  /// The icon to show: outline or filled, chosen by the caller.
  final KezinIcons icon;

  final bool selected;
  final VoidCallback? onPressed;
  final KezinBadge? badge;
  final FocusNode? focusNode;

  /// What a visible [badge] adds to the parent's accessible label: its
  /// `semanticLabel`, or the count text of a count badge.
  static String? badgeSemanticLabel(KezinBadge? badge) {
    if (badge == null || !badge.isVisible) return null;
    return badge.semanticLabel ??
        (badge.type == KezinBadgeType.count
            ? KezinBadge.countText(badge.count)
            : null);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final enabled = onPressed != null;
    Color dim(Color color) =>
        enabled ? color : color.withValues(alpha: KezinState.disabledContent);
    final labelColor = dim(
      selected ? scheme.onSurface : scheme.onSurfaceVariant,
    );
    final badgeLabel = badgeSemanticLabel(badge);
    return KezinActionFrame(
      style: KezinActionStyle(
        content: labelColor,
        stateLayer: selected ? scheme.onSecondaryContainer : scheme.onSurface,
        focusRing: scheme.primary,
      ),
      shape: KezinShape.shapeNone,
      enabled: enabled,
      onTap: onPressed,
      selected: selected,
      focusNode: focusNode,
      delegateStates: true,
      minSize: const Size(
        KezinSize.navigationRail,
        KezinSize.touchTargetMobile,
      ),
      padding: const EdgeInsets.symmetric(vertical: KezinSpacing.spacing4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The badge's meaning follows the label (see below).
          ExcludeSemantics(
            child: _Indicator(
              icon: icon,
              iconColor: dim(
                selected
                    ? scheme.onSecondaryContainer
                    : scheme.onSurfaceVariant,
              ),
              badge: badge,
            ),
          ),
          const SizedBox(height: KezinSpacing.spacing4),
          // Keeps the labels of neighbouring slots apart.
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: KezinSpacing.spacing2,
            ),
            child: _Label(label: label, color: labelColor),
          ),
          if (badgeLabel != null)
            Semantics(label: badgeLabel, child: const SizedBox.shrink()),
        ],
      ),
    );
  }
}

/// The `label/medium` label: up to two lines between words. A single word
/// stays on one line and shrinks when the slot is too narrow for it, in the
/// height of a full line so that the icons of a row stay level.
class _Label extends StatelessWidget {
  const _Label({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = context.kezinText.labelMedium?.copyWith(color: color);
    if (label.trim().contains(' ')) {
      return Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: style,
      );
    }
    final fontSize = style?.fontSize;
    final lineHeight = style?.height;
    return SizedBox(
      height: fontSize == null || lineHeight == null
          ? null
          : MediaQuery.textScalerOf(context).scale(fontSize) * lineHeight,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, maxLines: 1, style: style),
      ),
    );
  }
}

/// Figma `Indicator`: 56 × 32, Corner/Full, with the state layer and focus
/// ring of the enclosing frame, the icon and the dot badge at (34, 4).
class _Indicator extends StatelessWidget {
  const _Indicator({
    required this.icon,
    required this.iconColor,
    required this.badge,
  });

  final KezinIcons icon;
  final Color iconColor;
  final KezinBadge? badge;

  @override
  Widget build(BuildContext context) {
    final states = KezinActionStates.maybeOf(context);
    final ring = states?.focusRing;
    final badge = this.badge;
    return SizedBox(
      width: KezinSize.navigationIndicatorWidth,
      height: KezinSize.navigationIndicatorHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: KezinShape.shapeFull.copyWith(
                  side: ring ?? BorderSide.none,
                ),
                color: states?.stateLayer,
              ),
            ),
          ),
          Center(child: KezinIcon(icon, color: iconColor)),
          if (badge != null && badge.isVisible)
            PositionedDirectional(
              start: KezinSize.navigationBadgeOffsetX,
              top: KezinSize.navigationBadgeOffsetY,
              child: badge,
            ),
        ],
      ),
    );
  }
}
