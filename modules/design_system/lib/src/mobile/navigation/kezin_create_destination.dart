import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_states.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The raised ⊕ of `Product/Mobile/BottomNavigation` («Создать встречу»):
/// a 64 circle in `Brand` (Elevation 3) holding `Add` 28 in `On Brand`,
/// and [label] in `label/medium` `On Surface Variant` 10 below it,
/// ellipsized to the width it is given (the 72 slot of the bar).
///
/// Circle and label are one action (one Tab stop, one button named by
/// [label]); hover and press draw the `On Brand` state layer and keyboard
/// focus a 2 dp `Primary` ring on the circle. It is never selected. Lives
/// in the design system because it is built on the action frame, like the
/// vertical `KezinNavigationItem`.
class KezinCreateDestination extends StatelessWidget {
  const KezinCreateDestination({
    required this.label,
    required this.onPressed,
    this.focusNode,
    super.key,
  }) : assert(label != '', 'The create action needs a label');

  final String label;
  final VoidCallback onPressed;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    return KezinActionFrame(
      style: KezinActionStyle(
        content: scheme.onSurfaceVariant,
        stateLayer: context.kezinBrand.onBrand,
        focusRing: scheme.primary,
      ),
      shape: const RoundedRectangleBorder(),
      enabled: true,
      onTap: onPressed,
      focusNode: focusNode,
      delegateStates: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _Circle(),
          const SizedBox(
            height:
                KezinSize.bottomNavigationCreateLabelTop -
                KezinSize.bottomNavigationCreateTop -
                KezinSize.bottomNavigationCreateButton,
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: context.kezinText.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          // Keeps a small gap under the label inside the hit area.
          const SizedBox(height: KezinSpacing.spacing4),
        ],
      ),
    );
  }
}

/// The 64 circle with the state layer and focus ring the frame hands down.
class _Circle extends StatelessWidget {
  const _Circle();

  @override
  Widget build(BuildContext context) {
    final brand = context.kezinBrand;
    final states = KezinActionStates.maybeOf(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const CircleBorder(),
        color: brand.brand,
        shadows: context.kezinElevations.level3,
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: CircleBorder(side: states?.focusRing ?? BorderSide.none),
          color: states?.stateLayer,
        ),
        child: SizedBox.square(
          dimension: KezinSize.bottomNavigationCreateButton,
          child: Center(
            child: KezinIcon(
              KezinIcons.add,
              size: KezinSize.bottomNavigationCreateIcon,
              color: brand.onBrand,
            ),
          ),
        ),
      ),
    );
  }
}
