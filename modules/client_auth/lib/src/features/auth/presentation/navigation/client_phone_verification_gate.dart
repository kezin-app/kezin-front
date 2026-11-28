import 'dart:async';

import 'package:shared/shared.dart';

/// [PhoneVerificationGate] of the client app (Story 101.4, D5): reads the
/// current user, and opens [PhoneVerificationRouteContract] through
/// `routes` when its phone is not verified yet. Calls made while the flow
/// is open share its result.
class ClientPhoneVerificationGate implements PhoneVerificationGate {
  ClientPhoneVerificationGate({
    required this._currentUser,
    required this._routes,
  });

  final User? Function() _currentUser;
  final ClientRouteRegistry _routes;
  Completer<bool>? _pending;

  @override
  Future<bool> ensureVerified() {
    final user = _currentUser();
    // A guest meets the auth wall first (Story 101.7), not this gate.
    if (user == null) return Future.value(false);
    if (user.isVerified) return Future.value(true);
    final pending = _pending;
    if (pending != null) return pending.future;
    final completer = _pending = Completer<bool>();
    _routes.open(
      PhoneVerificationRouteContract(
        onCompleted: (verified) {
          if (_pending == completer) _pending = null;
          if (!completer.isCompleted) completer.complete(verified);
        },
      ),
    );
    return completer.future;
  }
}
