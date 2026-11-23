import 'package:design_system/src/foundation/tokens/kezin_motion.dart';
import 'package:material_ui/material_ui.dart';

/// Repeats a 0–1 phase every [KezinMotion.durationLoop] and rebuilds
/// [builder] with it, for indeterminate progress and the skeleton shimmer.
///
/// With a [shared] clock (from `KezinShimmerScope`) it follows that clock;
/// otherwise it runs its own. When the platform asks for reduced motion
/// the loop does not run and [builder] gets [staticPhase] once, a still
/// frame that still reads as loading.
class KezinLoop extends StatefulWidget {
  const KezinLoop({
    required this.builder,
    this.staticPhase = 0,
    this.shared,
    super.key,
  });

  final Widget Function(BuildContext context, double phase) builder;
  final double staticPhase;
  final Animation<double>? shared;

  @override
  State<KezinLoop> createState() => _KezinLoopState();
}

class _KezinLoopState extends State<KezinLoop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: KezinMotion.durationLoop,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(KezinLoop oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.shared != null || MediaQuery.disableAnimationsOf(context)) {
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
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.builder(context, widget.staticPhase);
    }
    final clock = widget.shared ?? _controller;
    return AnimatedBuilder(
      animation: clock,
      builder: (context, _) => widget.builder(context, clock.value),
    );
  }
}
