import 'package:admin_api/admin_api.dart';
import 'package:admin_auth/src/common/presentation/extensions/admin_auth_context_x.dart';
import 'package:admin_auth/src/features/sign_in/domain/failures/sign_in_failure.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

extension SignInFailureTextX on Failure {
  /// The sign-in message of this failure; the lockout end is shown as the
  /// local time in the UI language. An unknown error code is the generic
  /// sign-in message, transport failures the shared texts.
  String signInMessage(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      StaffCredentialsInvalidFailure() => l10n.authErrorCredentialsInvalid,
      StaffAccountLockedFailure(:final blockedUntil?) =>
        l10n.authErrorAccountLocked(
          DateFormat.Hm(
            Localizations.localeOf(context).toLanguageTag(),
          ).format(blockedUntil.toLocal()),
        ),
      StaffAccountLockedFailure() => l10n.authErrorAccountLockedNoTime,
      StaffAccountDisabledFailure() => l10n.authErrorAccountDisabled,
      StaffAccountSuspendedFailure() => l10n.authErrorAccountSuspended,
      StaffSignInRateLimitedFailure() => l10n.authErrorRateLimited,
      AdminApiFailure() => l10n.authErrorGeneric,
      _ => messageTextOrDefault(context),
    };
  }
}
