import 'dart:async';

import 'package:client_app/src/common/presentation/navigation/pending_intent_coordinator.dart';

/// Connects the app's sign-in, sign-out and account-change events to the
/// [PendingIntentCoordinator] (Story 101.7, D4, D6).
class PendingIntentWiring {
  PendingIntentWiring({
    required this.coordinator,
    required this.completeReSignIn,
  });

  final PendingIntentCoordinator coordinator;

  /// Ends a re-sign-in after an expired session; true when it was one.
  final bool Function() completeReSignIn;

  /// A sign-in or registration completed. A re-sign-in closes onto the same
  /// screen and resumes nothing.
  void onAuthenticated() {
    if (completeReSignIn()) return;
    unawaited(coordinator.onAuthenticated());
  }

  /// Another account than the one that expired signed in.
  void onOtherAccountSignedIn() => unawaited(coordinator.clear());

  /// Forgets the intent first, so it cannot race with a later save, then
  /// runs [logout].
  Future<void> onLoggedOut(void Function() logout) async {
    try {
      await coordinator.clear();
    } finally {
      logout();
    }
  }
}
