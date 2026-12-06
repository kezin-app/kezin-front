import 'package:flutter/widgets.dart';

/// Centers [child] in a scroll view, so an empty list can be pulled too.
class PullableCenter extends StatelessWidget {
  const PullableCenter({required this.physics, required this.child, super.key});

  final ScrollPhysics physics;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: physics,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Center(child: child),
      ),
    ),
  );
}
