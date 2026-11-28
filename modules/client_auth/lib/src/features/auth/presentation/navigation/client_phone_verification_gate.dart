import 'dart:async';

import 'package:shared/shared.dart';

/// [PhoneVerificationGate] of the client app (Story 101.4, D5): reads the
/// current user, and opens [PhoneVerificationRouteContract] through
/// `routes` when its phone is not verified yet. Calls made while the flow
/// is open share its result. A failing opener completes with false and
/// leaves the gate usable.
class ClientPhoneVerificationGate implements PhoneVerificationGate {
  ClientPhoneVerificationGate({
    required this._currentUser,
    required this._routes,
  });

  /// The signed-in user once it has loaded (a refresh may be running).
  final Future<User?> Function() _currentUser;
  final ClientRouteRegistry _routes;
  Completer<bool>? _pending;

  @override
  Future<bool> ensureVerified() async {
    final pending = _pending;
    if (pending != null) return pending.future;
    final user = await _currentUser();
    // A guest meets the auth wall first (Story 101.7), not this gate.
    if (user == null) return false;
    if (user.isVerified) return true;
    // Another call may have opened the flow while the user loaded.
    if (_pending case final other?) return other.future;
    final completer = _pending = Completer<bool>();
    void complete({required bool verified}) {
      if (_pending == completer) _pending = null;
      if (!completer.isCompleted) completer.complete(verified);
    }

    try {
      _routes.open(
        PhoneVerificationRouteContract(
          onCompleted: (verified) => complete(verified: verified),
        ),
      );
    } on Object {
      // No opener, or the opener threw: not verified, the gate stays usable.
      complete(verified: false);
    }
    return completer.future;
  }
}
