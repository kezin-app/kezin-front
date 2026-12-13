import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

/// The way out of a compliance page that names nothing, also when the page is
/// the only one of the section (a pasted link).
extension BackToListX on BuildContext {
  /// Returns to the list [name] as it was left, or opens [list] in place of
  /// this page when it was never opened.
  void backTo(String name, PageRouteInfo list) {
    final router = this.router;
    if (router.stackData.any((data) => data.name == name)) {
      router.popUntilRouteWithName(name);
    } else {
      unawaited(router.replace(list));
    }
  }
}
