import 'package:design_system/src/foundation/tokens/kezin_motion.dart';
import 'package:material_ui/material_ui.dart';

/// Enter and exit timing of the design-system overlay routes: Figma
/// `motion/duration/enter` and `exit` with the standard easing, and no
/// animation when the platform asks for reduced motion.
abstract final class KezinOverlayMotion {
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static AnimationStyle style(BuildContext context) => reduced(context)
      ? AnimationStyle.noAnimation
      : const AnimationStyle(
          duration: KezinMotion.durationEnter,
          reverseDuration: KezinMotion.durationExit,
          curve: KezinMotion.easingStandard,
          reverseCurve: KezinMotion.easingStandard,
        );

  /// Transition duration of a `showGeneralDialog` route.
  static Duration duration(BuildContext context) => reduced(context)
      ? KezinMotion.durationReduced
      : KezinMotion.durationEnter;

  /// Exit duration of a general route.
  static Duration exitDuration(BuildContext context) =>
      reduced(context) ? KezinMotion.durationReduced : KezinMotion.durationExit;
}
