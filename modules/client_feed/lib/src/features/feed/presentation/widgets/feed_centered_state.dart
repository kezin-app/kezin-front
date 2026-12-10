import 'package:flutter/widgets.dart';

/// A state of the feed (loading, error, empty) in the middle of the space
/// the list would take, as a box in the feed's scroll view. The state views
/// measure their own height, so this is not a `SliverFillRemaining`.
class FeedCenteredState extends StatelessWidget {
  const FeedCenteredState({required this.child, super.key});

  /// The share of the screen height the state takes at least.
  static const double minHeightFactor = 0.5;

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: MediaQuery.sizeOf(context).height * minHeightFactor,
    ),
    child: Center(child: child),
  );
}
