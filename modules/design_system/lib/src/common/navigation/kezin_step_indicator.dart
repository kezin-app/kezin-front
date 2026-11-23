import 'package:design_system/src/common/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/StepIndicator`: compact progress through a flow of [count]
/// steps, for example registration.
///
/// The design-system text "Step k of n" in `label/large` `On Surface`
/// above [count] segments 4 high (Corner/Full, gap 8) filling the width;
/// segments up to the current step are `Primary`, the rest `Surface
/// Container High`. Screen readers read the text only, as a live region,
/// so a change of step is announced.
class KezinStepIndicator extends StatelessWidget {
  const KezinStepIndicator({
    required this.count,
    required this.currentIndex,
    super.key,
  }) : assert(count >= 2 && count <= 5, 'A step indicator has 2 to 5 steps'),
       assert(
         currentIndex >= 0 && currentIndex < count,
         'currentIndex must point to a step',
       );

  /// Number of steps (Figma 3).
  final int count;

  /// Figma `Current`, 0-based.
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    return KezinFiniteWidth(
      fallback: KezinSize.stepIndicatorDefaultWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              context.designL10n.stepIndicatorText(currentIndex + 1, count),
              style: context.kezinText.labelLarge?.copyWith(
                color: scheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: KezinSpacing.spacing8),
          Row(
            children: [
              for (var i = 0; i < count; i++) ...[
                if (i > 0) const SizedBox(width: KezinSpacing.spacing8),
                Expanded(
                  child: SizedBox(
                    height: KezinSize.stepIndicatorSegment,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: i <= currentIndex
                            ? scheme.primary
                            : scheme.surfaceContainerHigh,
                        borderRadius: KezinShape.radiusFull,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
