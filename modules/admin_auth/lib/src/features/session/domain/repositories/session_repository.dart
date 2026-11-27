import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// Interim admin session: whether tokens are stored, the current user, and
/// sign-out. Replaced by `staff_session` in story 201.4.
abstract class SessionRepository {
  Future<bool> hasSession();

  FutureEither<User> getCurrentUser({ApiCancelToken? cancelToken});

  /// Signs out on the server; the stored tokens are cleared either way.
  FutureEither<void> signOut();

  Future<void> clearSession();
}
