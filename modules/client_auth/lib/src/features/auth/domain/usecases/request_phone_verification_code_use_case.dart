import 'dart:async';

import 'package:client_auth/src/features/auth/domain/analytics/phone_verification_events.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/features/auth/domain/repositories/phone_verification_repository.dart';
import 'package:client_auth/src/features/auth/domain/usecases/request_sms_code_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Sends a phone-verification code to the number of a signed-in Apple /
/// Google account (BRQ-01 R6); an incomplete or malformed number fails
/// with [InvalidPhoneNumberFailure] and sends nothing (A7).
@lazySingleton
class RequestPhoneVerificationCodeUseCase
    extends UseCase<SmsCodeRequest, PhoneNumber> {
  RequestPhoneVerificationCodeUseCase(this._repository);

  static const _step = 'request_code';

  final PhoneVerificationRepository _repository;

  @override
  FutureEither<SmsCodeRequest> call(PhoneNumber params) async {
    if (!RequestSmsCodeUseCase.isValid(params)) {
      return Left(InvalidPhoneNumberFailure(source: '$runtimeType'));
    }
    final result = await _repository.requestCode(params);
    result.fold(
      (failure) => unawaited(
        Analytics.track(PhoneVerificationUseCaseEvent.failure(_step, failure)),
      ),
      (_) => unawaited(
        Analytics.track(PhoneVerificationUseCaseEvent.success(_step)),
      ),
    );
    return result;
  }
}
