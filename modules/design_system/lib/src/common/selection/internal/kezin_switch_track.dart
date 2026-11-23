import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_motion.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Switch` `Track` and `Thumb`: 52 × 32, Corner/Full, stroke 2.
/// Off: `Surface Container Highest` with an `Outline` stroke and a 16
/// `Outline` thumb at the start. On: `Primary` with a 24 `On Primary`
/// thumb 4 from the end. The thumb moves instantly under reduced motion.
class KezinSwitchTrack extends StatelessWidget {
  const KezinSwitchTrack({required this.selected, super.key});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? KezinMotion.durationReduced
        : KezinMotion.durationShort;
    final thumb = selected ? KezinSize.switchThumbOn : KezinSize.switchThumbOff;
    // The Off thumb is centred in a track-high square at the start; the On
    // thumb keeps the same inset from the end.
    final inset = (KezinSize.switchTrackHeight - thumb) / 2;

    return SizedBox(
      width: KezinSize.switchTrackWidth,
      height: KezinSize.switchTrackHeight,
      child: Stack(
        children: [
          // The stroke is drawn inside the track; the thumb is placed from
          // the track edges, as in Figma, not from inside the stroke.
          Positioned.fill(
            child: AnimatedContainer(
              duration: duration,
              curve: KezinMotion.easingStandard,
              decoration: ShapeDecoration(
                color: selected
                    ? scheme.primary
                    : scheme.surfaceContainerHighest,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: selected ? scheme.primary : scheme.outline,
                    width: KezinSize.strokeEmphasized,
                  ),
                ),
              ),
            ),
          ),
          AnimatedPositionedDirectional(
            duration: duration,
            curve: KezinMotion.easingStandard,
            start: selected
                ? KezinSize.switchTrackWidth - inset - thumb
                : inset,
            top: inset,
            width: thumb,
            height: thumb,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: const CircleBorder(),
                color: selected ? scheme.onPrimary : scheme.outline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
