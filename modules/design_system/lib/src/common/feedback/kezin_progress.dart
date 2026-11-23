import 'dart:math' as math;

import 'package:design_system/src/common/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/common/feedback/internal/kezin_linear_progress_painter.dart';
import 'package:design_system/src/common/feedback/internal/kezin_loop.dart';
import 'package:design_system/src/common/feedback/internal/kezin_ring_painter.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Type` of `Shared/Progress`.
enum KezinProgressType {
  /// An 8 dp fully rounded track that fills the width.
  linear,

  /// A 48 dp ring.
  circular,
}

/// `Shared/Progress`: how far an operation has come.
///
/// [value] (0–1, clamped) is `Mode=Determinate`; null (or NaN) is
/// `Mode=Indeterminate`, a moving `Primary` segment or arc that stops at
/// a still Figma frame when the platform asks for reduced motion. The
/// track is `Surface Container Highest`. [valueLabel] is the optional
/// `Percent` text (`label/large` `On Surface Variant`, 12 after the
/// indicator), formatted by the caller.
///
/// Screen readers get one progress bar named [semanticLabel] (by default
/// the design-system "Loading") with the value in percent ("45%") or,
/// indeterminate, a loading indicator; the animation is never announced.
/// The linear type fills the width; where it is unbounded it is 320.
class KezinProgress extends StatelessWidget {
  const KezinProgress({
    this.type = KezinProgressType.linear,
    this.value,
    this.valueLabel,
    this.semanticLabel,
    super.key,
  });

  final KezinProgressType type;

  /// Progress from 0 to 1; null is indeterminate.
  final double? value;

  /// Figma `Percent`; null hides it.
  final String? valueLabel;

  /// Accessible name, for example what is loading.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final raw = this.value;
    final value = raw == null || raw.isNaN ? null : raw.clamp(0.0, 1.0);
    final valueLabel = this.valueLabel;
    final linear = type == KezinProgressType.linear;
    final indicator = linear
        ? _LinearIndicator(value: value)
        : _CircularIndicator(value: value);
    final label = valueLabel == null
        ? null
        : Text(
            valueLabel,
            style: context.kezinText.labelLarge?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          );

    return Semantics(
      container: true,
      label: semanticLabel ?? context.designL10n.actionLoading,
      role: value == null
          ? SemanticsRole.loadingSpinner
          : SemanticsRole.progressBar,
      value: value == null ? null : '${(value * 100).round()}%',
      minValue: value == null ? null : '0',
      maxValue: value == null ? null : '100',
      child: ExcludeSemantics(
        child: linear
            ? KezinFiniteWidth(
                fallback: KezinSize.progressLinearDefaultWidth,
                child: Row(
                  spacing: KezinSpacing.spacing12,
                  children: [
                    Expanded(child: indicator),
                    ?label,
                  ],
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: KezinSpacing.spacing12,
                children: [indicator, ?label],
              ),
      ),
    );
  }
}

class _LinearIndicator extends StatelessWidget {
  const _LinearIndicator({required this.value});

  final double? value;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final direction = Directionality.of(context);
    final value = this.value;

    return SizedBox(
      height: KezinSize.progressLinear,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: KezinShape.radiusFull,
        ),
        child: value != null
            ? CustomPaint(
                painter: KezinLinearProgressPainter(
                  color: scheme.primary,
                  textDirection: direction,
                  value: value,
                ),
                size: Size.infinite,
              )
            : KezinLoop(
                // Figma's indeterminate frame: the segment in the middle.
                staticPhase: 0.5,
                builder: (context, phase) => CustomPaint(
                  painter: KezinLinearProgressPainter(
                    color: scheme.primary,
                    textDirection: direction,
                    phase: phase,
                  ),
                  size: Size.infinite,
                ),
              ),
      ),
    );
  }
}

class _CircularIndicator extends StatelessWidget {
  const _CircularIndicator({required this.value});

  final double? value;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final value = this.value;

    return SizedBox.square(
      dimension: KezinSize.progressCircularIndicator,
      child: value != null
          ? CustomPaint(
              painter: KezinRingPainter(
                track: scheme.surfaceContainerHighest,
                color: scheme.primary,
                sweep: value,
                strokeWidth: KezinSize.progressCircularIndicatorStroke,
              ),
            )
          : KezinLoop(
              builder: (context, phase) => Transform.rotate(
                angle: 2 * math.pi * phase,
                child: CustomPaint(
                  painter: KezinRingPainter(
                    track: scheme.surfaceContainerHighest,
                    color: scheme.primary,
                    sweep: kezinIndeterminateSweep,
                    strokeWidth: KezinSize.progressCircularIndicatorStroke,
                  ),
                  size: Size.infinite,
                ),
              ),
            ),
    );
  }
}
