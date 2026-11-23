import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Type` of `Shared/FAB`.
enum KezinFabType {
  /// Icon only, fixed 56 × 56; [KezinFab.label] is its accessible name.
  regular,

  /// Icon and label, 56 high, hugging the label.
  extended,
}

/// `Shared/FAB`: the main action of a screen, one per screen.
///
/// Placement (bottom right above the navigation, collapsing on scroll) is
/// the parent's job.
class KezinFab extends StatelessWidget {
  const KezinFab({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.type = KezinFabType.regular,
    super.key,
  }) : assert(label != '', 'A FAB needs a label');

  /// Figma `Icon`.
  final KezinIcons icon;

  /// Figma `Label`: shown by [KezinFabType.extended], the accessible name of
  /// both types.
  final String label;

  final VoidCallback? onPressed;
  final KezinFabType type;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final enabled = onPressed != null;
    final style = enabled
        ? KezinActionStyle(
            background: scheme.primary,
            content: scheme.onPrimary,
            stateLayer: scheme.onPrimary,
            focusRing: scheme.onPrimary,
            shadows: context.kezinElevations.level3,
          )
        : KezinActionStyle.disabled(scheme, focusRing: scheme.onPrimary);

    return switch (type) {
      KezinFabType.regular => Center(
        widthFactor: 1,
        heightFactor: 1,
        child: KezinActionFrame(
          style: style,
          shape: KezinShape.shapeLarge,
          enabled: enabled,
          onTap: onPressed,
          semanticLabel: label,
          minSize: const Size.square(KezinSize.fab),
          padding: const EdgeInsets.all(KezinSpacing.spacing16),
          child: KezinIcon(icon),
        ),
      ),
      KezinFabType.extended => KezinActionFrame(
        style: style,
        shape: KezinShape.shapeLarge,
        enabled: enabled,
        onTap: onPressed,
        minSize: const Size(KezinSize.fab, KezinSize.fab),
        padding: const EdgeInsets.fromLTRB(
          KezinSpacing.spacing16,
          KezinSpacing.spacing16,
          KezinSpacing.spacing20,
          KezinSpacing.spacing16,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: KezinSpacing.spacing12,
          children: [
            KezinIcon(icon),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.kezinText.labelLarge?.copyWith(
                  color: style.content,
                ),
              ),
            ),
          ],
        ),
      ),
    };
  }
}
