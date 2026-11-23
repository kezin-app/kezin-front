import 'package:design_system/src/foundation/tokens/kezin_motion.dart';
import 'package:material_ui/material_ui.dart';

/// One clock for every `KezinSkeleton` shimmer below it, so the bones of a
/// loading screen sweep together instead of each on its own phase. A
/// shimmer without a scope runs its own clock. The clock stops when the
/// platform asks for reduced motion.
class KezinShimmerScope extends StatefulWidget {
  const KezinShimmerScope({required this.child, super.key});

  final Widget child;

  /// The shared shimmer phase (0–1) above [context], if any.
  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShimmerClock>()?.animation;

  @override
  State<KezinShimmerScope> createState() => _KezinShimmerScopeState();
}

class _KezinShimmerScopeState extends State<KezinShimmerScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: KezinMotion.durationLoop,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _ShimmerClock(animation: _controller, child: widget.child);
}

class _ShimmerClock extends InheritedWidget {
  const _ShimmerClock({required this.animation, required super.child});

  final Animation<double> animation;

  @override
  bool updateShouldNotify(_ShimmerClock oldWidget) =>
      oldWidget.animation != animation;
}
