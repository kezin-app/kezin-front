import 'dart:async';

import 'package:admin_moderation/src/common/config/router/admin_moderation_router.dart';
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

/// The way out of a moderation page that cannot show its subject, also when
/// the page is the only one of the section (a pasted link).
extension BackToQueueX on BuildContext {
  /// Returns to the queue as it was left, or opens it when it was never
  /// opened.
  void backToQueue() {
    final router = this.router;
    final opened = router.stackData.any(
      (data) => data.name == AdminQueueRoute.name,
    );
    if (opened) {
      router.popUntilRouteWithName(AdminQueueRoute.name);
    } else {
      unawaited(router.replaceAll([const AdminQueueRoute()]));
    }
  }
}
