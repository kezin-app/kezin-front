import 'package:design_system/src/common/overlays/kezin_overlay_tone.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// The 64 dp `Icon Badge` of the Alert overlays: a circle of the tone
/// colour at 12 % with the 28 dp status icon in the tone colour. Decorative:
/// the title carries the meaning.
class KezinOverlayIconBadge extends StatelessWidget {
  const KezinOverlayIconBadge({required this.tone, super.key});

  final KezinOverlayTone tone;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final color = switch (tone) {
      KezinOverlayTone.info => context.kezinBrand.brand,
      KezinOverlayTone.success => scheme.primary,
      KezinOverlayTone.warning => scheme.tertiary,
      KezinOverlayTone.error => scheme.error,
    };
    return ExcludeSemantics(
      child: Container(
        width: KezinSize.overlayIconBadge,
        height: KezinSize.overlayIconBadge,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          shape: const CircleBorder(),
          color: color.withValues(alpha: KezinState.badgeTint),
        ),
        child: KezinIcon(
          tone.icon,
          color: color,
          size: KezinSize.overlayStatusIcon,
        ),
      ),
    );
  }
}
