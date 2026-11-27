import 'package:admin_api/admin_api.dart';
import 'package:admin_auth/src/common/presentation/extensions/admin_auth_context_x.dart';
import 'package:admin_auth/src/features/password_setup/domain/failures/password_setup_failure.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

extension PasswordSetupFailureTextX on Failure? {
  /// The error under the password field: a broken length rule or a password
  /// the server refused.
  String? passwordErrorText(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      PasswordSetupValidationFailure(
        passwordError: PasswordRuleError.tooShort,
      ) =>
        l10n.passwordSetupErrorTooShort,
      PasswordSetupValidationFailure(
        passwordError: PasswordRuleError.tooLong,
      ) =>
        l10n.passwordSetupErrorTooLong,
      PasswordTooWeakFailure() => l10n.passwordSetupErrorTooWeak,
      _ => null,
    };
  }

  /// The error under the confirmation field.
  String? confirmationErrorText(BuildContext context) => switch (this) {
    PasswordSetupValidationFailure(confirmationMismatch: true) =>
      context.l10n.passwordSetupErrorMismatch,
    _ => null,
  };

  /// The message of the banner above the fields, for failures that do not
  /// belong to a field or to the invalid-link state. An unknown error code
  /// is the generic message, transport failures the shared texts.
  String? bannerText(BuildContext context) => switch (this) {
    null || PasswordSetupFailure() => null,
    AdminApiFailure() => context.l10n.passwordSetupErrorGeneric,
    final Failure failure => failure.messageTextOrDefault(context),
  };
}
