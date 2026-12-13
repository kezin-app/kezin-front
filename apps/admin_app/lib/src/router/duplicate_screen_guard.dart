import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';

/// Ignores a push of the screen that is already on top of its stack, so a
/// double click opens it once.
class DuplicateScreenGuard extends AutoRouteGuard {
  const DuplicateScreenGuard();

  /// Whether the top screen of [stack] is the one [match] would open.
  static bool isOnTop(StackRouter stack, RouteMatch<dynamic> match) {
    final top = stack.stack.lastOrNull?.routeData;
    return top != null &&
        top.name == match.name &&
        top.match == match.stringMatch &&
        const DeepCollectionEquality().equals(
          top.queryParams.rawMap,
          match.queryParams.rawMap,
        );
  }

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final onTop = isOnTop(router, resolver.route);
    resolver.next(!onTop);
    // A replace takes the old screen off without a redraw and leaves that to
    // the push, so a rejected push must still redraw the stack.
    if (onTop) router.notifyAll(forceUrlRebuild: true);
  }
}
