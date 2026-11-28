import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:core/core.dart';

/// Sign-in by phone number and SMS code (BRQ-01 S3).
abstract interface class AuthRepository {
  /// Sends a sign-in code to [phone] (`auth_request_sms_code`).
  FutureEither<SmsCodeRequest> requestSmsCode(PhoneNumber phone);

  /// Verifies the code (`auth_verify_sms_code`); a sign-in stores the
  /// tokens before it returns.
  FutureEither<SmsSignInOutcome> verifySmsCode(VerifySmsCodeParams params);
}
