import 'dart:async';

import 'package:client_auth/src/features/auth/domain/analytics/phone_verification_events.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/features/auth/domain/repositories/phone_verification_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Verifies the phone code (BRQ-01 R6): a free number becomes the
/// account's verified phone; a number of another account asks for the
/// link confirmation (A12, AC8).
@lazySingleton
class VerifyPhoneUseCase
    extends UseCase<PhoneVerificationOutcome, VerifySmsCodeParams> {
  VerifyPhoneUseCase(this._repository);

  static const _step = 'verify';

  final PhoneVerificationRepository _repository;

  @override
  FutureEither<PhoneVerificationOutcome> call(
    VerifySmsCodeParams params,
  ) async {
    final result = await _repository.verify(params);
    result.fold(
      (failure) => unawaited(
        Analytics.track(PhoneVerificationUseCaseEvent.failure(_step, failure)),
      ),
      (outcome) => unawaited(
        Analytics.track(
          PhoneVerificationUseCaseEvent.success(
            _step,
            outcome: switch (outcome) {
              PhoneVerified() => 'verified',
              PhoneLinkRequired() => 'link_confirmation_required',
            },
          ),
        ),
      ),
    );
    return result;
  }
}
