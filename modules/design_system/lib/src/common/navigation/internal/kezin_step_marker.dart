import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:material_ui/material_ui.dart';

/// Where one step of a `Shared/Stepper` stands.
enum KezinStepStatus { done, current, error, upcoming }

/// Figma `Step marker`: a 32 circle. Done: `Primary` with an `On Primary`
/// check; current: `Surface` with a 2 dp `Primary` stroke and the number in
/// `Primary`; error: the same in `Error`; upcoming: `Surface Container
/// High` with the number in `On Surface Variant`. Hidden from semantics:
/// the step announces its status in words.
class KezinStepMarker extends StatelessWidget {
  const KezinStepMarker({
    required this.number,
    required this.status,
    super.key,
  });

  /// 1-based position of the step.
  final int number;
  final KezinStepStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final (fill, stroke, content) = switch (status) {
      KezinStepStatus.done => (scheme.primary, null, scheme.onPrimary),
      KezinStepStatus.current => (
        scheme.surface,
        scheme.primary,
        scheme.primary,
      ),
      KezinStepStatus.error => (scheme.surface, scheme.error, scheme.error),
      KezinStepStatus.upcoming => (
        scheme.surfaceContainerHigh,
        null,
        scheme.onSurfaceVariant,
      ),
    };
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: KezinSize.stepMarker,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: fill,
            shape: CircleBorder(
              side: stroke == null
                  ? BorderSide.none
                  : BorderSide(
                      color: stroke,
                      width: KezinSize.strokeEmphasized,
                    ),
            ),
          ),
          child: Center(
            child: status == KezinStepStatus.done
                ? KezinIcon(
                    KezinIcons.check,
                    size: KezinSize.stepMarkerIcon,
                    color: content,
                  )
                : Text(
                    '$number',
                    maxLines: 1,
                    textScaler: TextScaler.noScaling,
                    style: context.kezinText.labelLarge?.copyWith(
                      color: content,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
