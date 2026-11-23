import 'package:design_system/src/common/feedback/internal/kezin_loop.dart';
import 'package:design_system/src/common/feedback/kezin_shimmer_scope.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:material_ui/material_ui.dart';

/// Opacity the skeleton bones fall to where the shimmer passes.
const double _shimmerTrough = 0.4;

/// The optional runtime shimmer of `Shared/Skeleton`: a soft band that
/// sweeps across [child] in the reading direction and dims the bones it
/// passes, keeping their colours. Under reduced motion the bones stay
/// still and fully drawn. Inside a `KezinShimmerScope` it follows the
/// scope's clock.
class KezinShimmer extends StatelessWidget {
  const KezinShimmer({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mask = context.kezinColors.onSurface;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return KezinLoop(
      shared: KezinShimmerScope.maybeOf(context),
      // A phase outside the bounds: no band is visible.
      staticPhase: -1,
      builder: (context, phase) => ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => LinearGradient(
          colors: [
            mask,
            mask.withValues(alpha: _shimmerTrough),
            mask,
          ],
          transform: _SlidingGradient(rtl ? 1 - phase : phase),
        ).createShader(bounds),
        child: child,
      ),
    );
  }
}

/// Moves the gradient from one bounds width before the box to one after.
class _SlidingGradient extends GradientTransform {
  const _SlidingGradient(this.phase);

  final double phase;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (2 * phase - 1), 0, 0);
}
