import 'package:material_ui/material_ui.dart';

/// Ties an overlay panel to the route that shows it.
///
/// A `show…` helper puts an unclaimed scope with its route around the
/// panel. The panel claims it: it rebuilds the scope with `claimed` true and
/// keeps the route only when the scope above it was unclaimed. A panel
/// placed inline inside another overlay therefore owns no route, and its
/// buttons cannot close the overlay around it.
class KezinOverlayScope extends InheritedWidget {
  const KezinOverlayScope({
    required this.route,
    required this.claimed,
    required super.child,
    super.key,
  });

  final Route<Object?>? route;
  final bool claimed;

  static KezinOverlayScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KezinOverlayScope>();

  /// The route a panel built at [context] owns, if any.
  static Route<Object?>? routeFor(BuildContext context) {
    final scope = maybeOf(context);
    return scope == null || scope.claimed ? null : scope.route;
  }

  @override
  bool updateShouldNotify(KezinOverlayScope oldWidget) =>
      oldWidget.route != route || oldWidget.claimed != claimed;
}

/// The claim of a panel: its subtree sees the route the panel owns.
class KezinOverlayClaim extends StatelessWidget {
  const KezinOverlayClaim({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => KezinOverlayScope(
    route: KezinOverlayScope.routeFor(context),
    claimed: true,
    child: child,
  );
}
