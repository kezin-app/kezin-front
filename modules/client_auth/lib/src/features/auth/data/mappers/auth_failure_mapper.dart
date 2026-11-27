import 'package:client_auth/src/features/auth/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_code_unusable_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_delivery_failed_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_limit_failure.dart';
import 'package:core/core.dart';

/// Maps backend failures of the SMS sign-in to their typed failures by
/// `details.error_code` (never by message text). Any other code, and every
/// transport failure, stays as it is.
extension AuthFailureMapper on Failure {
  Failure toAuthFailure() {
    final failure = this;
    final details = failure.details;
    if (failure is! BackendFailure || details == null) return failure;
    final retryAt = details.retryAt;
    return switch (details.errorCode) {
      'INVALID_PHONE_NUMBER' => InvalidPhoneNumberFailure(
        source: source,
        details: details,
      ),
      'OTP_NUMBER_LIMIT_REACHED' when retryAt != null =>
        OtpNumberLimitReachedFailure(
          retryAt: retryAt,
          source: source,
          details: details,
        ),
      'OTP_DEVICE_LIMIT_REACHED' when retryAt != null =>
        OtpDeviceLimitReachedFailure(
          retryAt: retryAt,
          source: source,
          details: details,
        ),
      'OTP_RESEND_TOO_EARLY' when retryAt != null => OtpResendTooEarlyFailure(
        retryAt: retryAt,
        source: source,
        details: details,
      ),
      'OTP_DELIVERY_FAILED' => OtpDeliveryFailedFailure(
        source: source,
        details: details,
      ),
      'OTP_CODE_INVALID' => OtpCodeInvalidFailure(
        attemptsLeft: details.attemptsLeft,
        source: source,
        details: details,
      ),
      'OTP_CODE_INVALIDATED' => OtpCodeInvalidatedFailure(
        source: source,
        details: details,
      ),
      'OTP_CODE_EXPIRED' => OtpCodeExpiredFailure(
        source: source,
        details: details,
      ),
      'OTP_REQUEST_NOT_FOUND' => OtpRequestNotFoundFailure(
        source: source,
        details: details,
      ),
      _ => failure,
    };
  }
}
