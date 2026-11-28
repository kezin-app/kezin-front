// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AdminAuthLocalizationsEn extends AdminAuthLocalizations {
  AdminAuthLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get authTitle => 'Sign in';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authSubmit => 'Sign in';

  @override
  String get authErrorCredentialsInvalid => 'Wrong email or password.';

  @override
  String authErrorAccountLocked(String time) {
    return 'Too many failed attempts. Sign-in is locked until $time.';
  }

  @override
  String get authErrorAccountLockedNoTime =>
      'Too many failed attempts. Sign-in is locked for now; try again later.';

  @override
  String get authErrorAccountDisabled =>
      'This account is disabled. Contact an administrator.';

  @override
  String get authErrorAccountSuspended => 'This account is suspended.';

  @override
  String get authErrorRateLimited =>
      'Too many sign-in attempts. Wait a minute and try again.';

  @override
  String get authErrorGeneric => 'Could not sign in. Try again.';

  @override
  String get passwordSetupTitle => 'Set your password';

  @override
  String get passwordSetupDescription =>
      'You will sign in to the admin with your email and this password.';

  @override
  String get passwordSetupPasswordLabel => 'New password';

  @override
  String get passwordSetupPasswordHelper => 'At least 12 characters.';

  @override
  String get passwordSetupConfirmationLabel => 'Repeat the password';

  @override
  String get passwordSetupSubmit => 'Set password';

  @override
  String get passwordSetupErrorTooShort => 'Use at least 12 characters.';

  @override
  String get passwordSetupErrorTooLong =>
      'The password is too long. Use fewer characters.';

  @override
  String get passwordSetupErrorMismatch => 'The passwords do not match.';

  @override
  String get passwordSetupErrorTooWeak =>
      'This password is too easy to guess. Choose another one.';

  @override
  String get passwordSetupErrorGeneric =>
      'Could not set the password. Try again.';

  @override
  String get passwordSetupLinkInvalidTitle => 'This link no longer works';

  @override
  String get passwordSetupLinkInvalidDescription =>
      'The setup link has already been used or is older than 72 hours. Ask the Admin for a new link.';

  @override
  String get passwordSetupGoToSignIn => 'Go to sign-in';

  @override
  String get passwordSetupSuccess =>
      'Password set. Sign in with your email and the new password.';

  @override
  String get authSessionEndedIdle =>
      'You were signed out after 30 minutes of inactivity.';

  @override
  String get authSessionEndedRevoked =>
      'Your session has ended. Sign in again.';
}
