import 'package:core/core.dart';

/// Whether a user is signed in on this device.
abstract interface class SessionStatusRepository {
  /// True when a session is kept on the device; a storage error is a
  /// failure.
  FutureEither<bool> isSignedIn();
}
