import 'dart:async';

import 'package:client_auth/src/features/auth/domain/analytics/authorization_events.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Verifies the SMS code (BRQ-01 S3.3–S3.4). An existing account is signed
/// in (its tokens stored); a new number keeps its registration token in
/// the [RegistrationTokenHolder] for the registration (S5, D5).
@lazySingleton
class VerifySmsCodeUseCase
    extends UseCase<SmsSignInOutcome, VerifySmsCodeParams> {
  VerifySmsCodeUseCase(this._repository, this._registrationTokenHolder);

  final AuthRepository _repository;
  final RegistrationTokenHolder _registrationTokenHolder;

  @override
  FutureEither<SmsSignInOutcome> call(VerifySmsCodeParams params) async {
    final result = await _repository.verifySmsCode(params);
    result.fold(
      (failure) => unawaited(
        Analytics.track(VerifySmsCodeUseCaseEvent.failure(failure)),
      ),
      (outcome) {
        switch (outcome) {
          case SmsSignedIn():
            _registrationTokenHolder.clear();
          case SmsRegistrationRequired(:final token):
            _registrationTokenHolder.hold(token);
        }
        unawaited(
          Analytics.track(
            VerifySmsCodeUseCaseEvent.success(
              outcome: switch (outcome) {
                SmsSignedIn() => 'signed_in',
                SmsRegistrationRequired() => 'registration_required',
              },
            ),
          ),
        );
      },
    );
    return result;
  }
}
