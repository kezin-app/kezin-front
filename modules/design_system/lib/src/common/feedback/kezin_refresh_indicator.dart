import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:material_ui/material_ui.dart';

/// The one pull-to-refresh of the app: wrap the scroll view of a screen that
/// reloads its content.
///
/// The spinner is the same on every platform and screen (`Primary` on
/// `Surface Container High`). It slides out of the line [edgeOffset] from the
/// top of the scroll view, fully visible from the first pixel of the pull
/// (no fade-in), and stops [displacement] below that line while it spins. A
/// screen with a header that stays put while the page is pulled passes the
/// header's height as [edgeOffset], so the spinner comes out from under it
/// instead of appearing over it.
///
/// [onRefresh] completes when the reload ends; the spinner goes away then.
/// The scroll view needs `AlwaysScrollableScrollPhysics` to be pulled when
/// its content is short.
class KezinRefreshIndicator extends StatefulWidget {
  const KezinRefreshIndicator({
    required this.onRefresh,
    required this.child,
    this.edgeOffset = 0,
    this.displacement = 40,
    super.key,
  });

  /// Reloads the content; completes when the request ends.
  final RefreshCallback onRefresh;

  /// The scroll view.
  final Widget child;

  /// Distance of the line the spinner slides out of from the top of the
  /// scroll view.
  final double edgeOffset;

  /// Distance of the spinner from [edgeOffset] while it spins.
  final double displacement;

  /// Diameter of the spinner.
  static const double spinnerSize = 49;

  @override
  State<KezinRefreshIndicator> createState() => _KezinRefreshIndicatorState();
}

class _KezinRefreshIndicatorState extends State<KezinRefreshIndicator> {
  /// How far the scroll view is pulled past its start, 0 or more.
  double _pulled = 0;

  /// The pull on a platform that clamps at the start (no negative pixels):
  /// the over-scroll the scroll view refused, halved as the stock indicator
  /// does.
  double _clampedPull = 0;
  RefreshIndicatorStatus? _status;

  double get _fullExtent =>
      widget.displacement + KezinRefreshIndicator.spinnerSize;

  bool get _spinning =>
      _status == RefreshIndicatorStatus.snap ||
      _status == RefreshIndicatorStatus.refresh;

  bool get _settling => _spinning || _status == RefreshIndicatorStatus.done;

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    final metrics = notification.metrics;
    if (notification is OverscrollNotification &&
        notification.overscroll < 0 &&
        notification.dragDetails != null) {
      _clampedPull -= notification.overscroll / 2;
    } else if (notification is ScrollEndNotification ||
        metrics.pixels > metrics.minScrollExtent) {
      _clampedPull = 0;
    }
    final bounce = metrics.pixels < 0 ? -metrics.pixels : 0.0;
    final pulled = bounce > _clampedPull ? bounce : _clampedPull;
    if (pulled != _pulled) setState(() => _pulled = pulled);
    return false;
  }

  void _onStatus(RefreshIndicatorStatus? status) {
    if (status != _status) setState(() => _status = status);
  }

  @override
  Widget build(BuildContext context) {
    final visible = switch (_status) {
      RefreshIndicatorStatus.snap ||
      RefreshIndicatorStatus.refresh => _fullExtent,
      RefreshIndicatorStatus.done => 0.0,
      _ => _pulled.clamp(0.0, _fullExtent),
    };
    return Stack(
      children: [
        RefreshIndicator.noSpinner(
          onRefresh: widget.onRefresh,
          onStatusChange: _onStatus,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: widget.child,
          ),
        ),
        PositionedDirectional(
          top: widget.edgeOffset,
          start: 0,
          end: 0,
          child: IgnorePointer(
            child: _SpinnerReveal(
              height: visible,
              fullExtent: _fullExtent,
              displacement: widget.displacement,
              spinning: _spinning,
              // Follows the finger while pulled, eases only once released.
              animate: _settling,
            ),
          ),
        ),
      ],
    );
  }
}

/// The spinner clipped to [height] below the edge line, its bottom leading:
/// it slides out of the line as [height] grows.
class _SpinnerReveal extends StatelessWidget {
  const _SpinnerReveal({
    required this.height,
    required this.fullExtent,
    required this.displacement,
    required this.spinning,
    required this.animate,
  });

  final double height;
  final double fullExtent;
  final double displacement;
  final bool spinning;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: height),
      duration: animate ? const Duration(milliseconds: 200) : Duration.zero,
      curve: Curves.easeOutCubic,
      builder: (context, height, spinner) => SizedBox(
        key: const ValueKey('kezin_refresh_reveal'),
        height: height,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.bottomCenter,
            minHeight: fullExtent,
            maxHeight: fullExtent,
            child: spinner,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(top: displacement),
        child: Align(
          alignment: Alignment.topCenter,
          child: RefreshProgressIndicator(
            semanticsLabel: MaterialLocalizations.of(
              context,
            ).refreshIndicatorSemanticLabel,
            value: spinning ? null : 0.75,
            valueColor: AlwaysStoppedAnimation(scheme.primary),
            backgroundColor: scheme.surfaceContainerHigh,
          ),
        ),
      ),
    );
  }
}
