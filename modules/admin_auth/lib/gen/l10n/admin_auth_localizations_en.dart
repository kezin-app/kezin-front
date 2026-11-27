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
  String get authErrorCredentialsInvalid => 'Wrong e-mail or password.';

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
}
