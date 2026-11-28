import 'dart:async';
import 'dart:convert';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_auth/src/features/password_setup/domain/analytics/password_setup_events.dart';
import 'package:admin_auth/src/features/password_setup/domain/failures/password_setup_failure.dart';
import 'package:admin_auth/src/features/password_setup/domain/repositories/password_setup_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

class SetUpPasswordParams {
  const SetUpPasswordParams({
    required this.token,
    required this.password,
    required this.confirmation,
  });

  final String token;
  final String password;
  final String confirmation;

  @override
  String toString() => 'SetUpPasswordParams(***)';
}

/// Sets the first staff password from a setup link (BRQ-13 §4.3, R11).
///
/// The password must be 12 characters (Unicode code points, as the
/// contract's `minLength`) to 72 bytes UTF-8 (bcrypt, D-10) and both entries
/// must be equal; the token must be 32 to 128 characters long. Otherwise
/// nothing is sent. Analytics carry neither the token nor the password.
@lazySingleton
class SetUpPasswordUseCase extends UseCase<Unit, SetUpPasswordParams> {
  SetUpPasswordUseCase(this._repository);

  final PasswordSetupRepository _repository;

  static const minPasswordCharacters = 12;
  static const maxPasswordBytes = 72;
  static const minTokenLength = 32;
  static const maxTokenLength = 128;

  /// Whether [token] has the contract's shape (32 to 128 characters); a link
  /// without one cannot work and shows the invalid-link state at once.
  bool isWellFormedToken(String? token) =>
      token != null &&
      token.length >= minTokenLength &&
      token.length <= maxTokenLength;

  @override
  FutureEither<Unit> call(SetUpPasswordParams params) async {
    final source = '$runtimeType.call';
    final token = params.token;
    if (!isWellFormedToken(token)) {
      return _tracked(Left(SetupTokenInvalidFailure(source: source)));
    }

    final password = params.password;
    final passwordError = switch (password) {
      _ when password.runes.length < minPasswordCharacters =>
        PasswordRuleError.tooShort,
      _ when utf8.encode(password).length > maxPasswordBytes =>
        PasswordRuleError.tooLong,
      _ => null,
    };
    final mismatch = params.confirmation != password;
    if (passwordError != null || mismatch) {
      return Left(
        PasswordSetupValidationFailure(
          source: source,
          passwordError: passwordError,
          confirmationMismatch: mismatch,
        ),
      );
    }

    return _tracked(
      await _repository.setUpPassword(token: token, password: password),
    );
  }

  static Either<Failure, Unit> _tracked(Either<Failure, Unit> result) {
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          PasswordSetupUseCaseEvent.failure(
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
              AnalyticsPropertyKeys.errorCode: _errorCode(failure),
            },
          ),
        ),
      ),
      (_) => unawaited(Analytics.track(PasswordSetupUseCaseEvent.success())),
    );
    return result;
  }
}

String? _errorCode(Failure failure) => switch (failure) {
  SetupTokenInvalidFailure() => 'SETUP_TOKEN_INVALID',
  PasswordTooWeakFailure() => 'PASSWORD_TOO_WEAK',
  AdminApiFailure(:final errorCode) => errorCode,
  _ => null,
};
