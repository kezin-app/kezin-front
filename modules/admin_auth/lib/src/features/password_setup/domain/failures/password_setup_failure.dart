import 'package:core/core.dart';

/// Password setup refusals with their own presentation. Other failures
/// (transport, unknown codes) stay as they are.
sealed class PasswordSetupFailure extends Failure {
  const PasswordSetupFailure({required super.source, super.details});
}

/// `SETUP_TOKEN_INVALID` (used, voided or older than 72 h), or a link
/// without a well-formed token: the person needs a new link from the Admin.
final class SetupTokenInvalidFailure extends PasswordSetupFailure {
  const SetupTokenInvalidFailure({required super.source, super.details});
}

/// `PASSWORD_TOO_WEAK`: the server refused the password.
final class PasswordTooWeakFailure extends PasswordSetupFailure {
  const PasswordTooWeakFailure({required super.source, super.details});
}

/// Why the password entry breaks the rules (D-10).
enum PasswordRuleError {
  /// Fewer than 12 characters.
  tooShort,

  /// More than 72 bytes UTF-8.
  tooLong,
}

/// The entries break the password rules; nothing was sent.
final class PasswordSetupValidationFailure extends PasswordSetupFailure {
  const PasswordSetupValidationFailure({
    required super.source,
    this.passwordError,
    this.confirmationMismatch = false,
  });

  final PasswordRuleError? passwordError;

  /// The second entry differs from the first.
  final bool confirmationMismatch;

  @override
  List<Object?> get props => [
    ...super.props,
    passwordError,
    confirmationMismatch,
  ];
}
