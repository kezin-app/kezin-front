import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';

extension PushRootPathX on StackRouter {
  /// Pushes the root-level route that [path] names over the current screen.
  ///
  /// `pushPath` asks the innermost router first and takes the first that
  /// matches. The Profile tab's empty-path shell route matches any path, so
  /// from inside the tab a root path such as the notification settings
  /// pushed another Profile page. This matches against the root collection
  /// and pushes by route name, so the nearest router that owns the route
  /// opens it, with the root guards still applied.
  Future<void> pushRootPath(String path) {
    final matches = root.matcher.match(path);
    if (matches == null) {
      throw FlutterError('Can not navigate to $path');
    }
    return root.pushAll([for (final m in matches) m.toPageRouteInfo()]);
  }
}
