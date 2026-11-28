import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

abstract class PasswordSetupRepository {
  /// Sets the first password of a staff account from its setup [token].
  /// Fails with `SetupTokenInvalidFailure` or `PasswordTooWeakFailure` for
  /// those error codes.
  FutureEither<Unit> setUpPassword({
    required String token,
    required String password,
  });
}
