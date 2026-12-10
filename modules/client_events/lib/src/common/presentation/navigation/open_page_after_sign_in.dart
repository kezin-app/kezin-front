import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/config/router/client_events_router.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// What a pending action of a guest does once the guest signed in: it opens
/// a page of the event they started from. The sign-in flow opens above that
/// page, so the guest's copy of it is still underneath and shows the view of
/// a guest. These close it first, so the fresh page replaces it and Back does
/// not return to the stale one.
extension OpenPageAfterSignInX on BuildContext {
  /// Opens the page of [eventId] (BRQ-01 S2, AC4). With [inviteToken] the
  /// private link page of that link, which the guest signed in from and which
  /// has been redeemed, closes too.
  void openEventPageAfterSignIn(String eventId, {String? inviteToken}) {
    final router = this.router
      ..removeWhere(
        (route) =>
            (route.name == EventPageRoute.name &&
                route.params.optString('eventId') == eventId) ||
            (inviteToken != null &&
                route.name == PrivateInviteRoute.name &&
                route.params.optString('token') == inviteToken),
      );
    unawaited(router.pushPath(ClientEventsPaths.eventPageOf(eventId)));
  }

  /// Opens the private link page of [token] (BRQ-07 S5).
  void openPrivateInviteAfterSignIn(String token) {
    final router = this.router
      ..removeWhere(
        (route) =>
            route.name == PrivateInviteRoute.name &&
            route.params.optString('token') == token,
      );
    unawaited(router.pushPath(ClientEventsPaths.privateInviteOf(token)));
  }
}
