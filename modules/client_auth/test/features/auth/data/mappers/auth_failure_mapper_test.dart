import 'package:client_auth/src/features/auth/data/mappers/auth_failure_mapper.dart';
import 'package:client_auth/src/features/auth/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_code_unusable_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_delivery_failed_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_limit_failure.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/auth_harness.dart';

void main() {
  final retryAt = DateTime.utc(2026, 11, 27, 11);

  final cases = <String, Matcher>{
    'INVALID_PHONE_NUMBER': isA<InvalidPhoneNumberFailure>(),
    'OTP_NUMBER_LIMIT_REACHED': isA<OtpNumberLimitReachedFailure>().having(
      (f) => f.retryAt,
      'retryAt',
      retryAt,
    ),
    'OTP_DEVICE_LIMIT_REACHED': isA<OtpDeviceLimitReachedFailure>(),
    'OTP_RESEND_TOO_EARLY': isA<OtpResendTooEarlyFailure>(),
    'OTP_DELIVERY_FAILED': isA<OtpDeliveryFailedFailure>(),
    'OTP_CODE_INVALID': isA<OtpCodeInvalidFailure>().having(
      (f) => f.attemptsLeft,
      'attemptsLeft',
      2,
    ),
    'OTP_CODE_INVALIDATED': isA<OtpCodeInvalidatedFailure>(),
    'OTP_CODE_EXPIRED': isA<OtpCodeExpiredFailure>(),
    'OTP_REQUEST_NOT_FOUND': isA<OtpRequestNotFoundFailure>(),
  };

  for (final MapEntry(key: code, value: matcher) in cases.entries) {
    test('maps $code by its error code', () {
      final failure = backendFailure(
        code,
        retryAt: retryAt,
        attemptsLeft: 2,
      ).toAuthFailure();

      expect(failure, matcher);
      expect(failure.source, 'test');
      expect(failure.details?.errorCode, code);
    });
  }

  test('keeps an unknown error code as a backend failure', () {
    final source = backendFailure('ACCOUNT_DELETION_PENDING');

    expect(source.toAuthFailure(), same(source));
  });

  test('keeps a limit without retry time as a backend failure', () {
    final source = backendFailure('OTP_NUMBER_LIMIT_REACHED');

    expect(source.toAuthFailure(), same(source));
  });

  test('keeps transport failures', () {
    const source = NoConnectionFailure(source: 'test');

    expect(source.toAuthFailure(), same(source));
  });
}
