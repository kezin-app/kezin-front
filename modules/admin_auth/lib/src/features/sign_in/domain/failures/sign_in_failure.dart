import 'package:core/core.dart';

/// Sign-in refusals with their own message (`admin_auth_sign_in` error
/// codes). Other failures (transport, unknown codes) stay as they are.
sealed class SignInFailure extends Failure {
  const SignInFailure({required super.source, super.details});
}

/// `STAFF_CREDENTIALS_INVALID`: wrong e-mail or wrong password (one message
/// that does not say which).
final class StaffCredentialsInvalidFailure extends SignInFailure {
  const StaffCredentialsInvalidFailure({required super.source, super.details});
}

/// `STAFF_ACCOUNT_LOCKED`: five failed sign-ins locked the account until
/// [blockedUntil] (UTC; null when the server did not say).
final class StaffAccountLockedFailure extends SignInFailure {
  const StaffAccountLockedFailure({
    required super.source,
    this.blockedUntil,
    super.details,
  });

  final DateTime? blockedUntil;

  @override
  List<Object?> get props => [...super.props, blockedUntil];
}

/// `STAFF_ACCOUNT_DISABLED`.
final class StaffAccountDisabledFailure extends SignInFailure {
  const StaffAccountDisabledFailure({required super.source, super.details});
}

/// `ACCOUNT_SUSPENDED`.
final class StaffAccountSuspendedFailure extends SignInFailure {
  const StaffAccountSuspendedFailure({required super.source, super.details});
}

/// `RATE_LIMITED`.
final class StaffSignInRateLimitedFailure extends SignInFailure {
  const StaffSignInRateLimitedFailure({required super.source, super.details});
}
