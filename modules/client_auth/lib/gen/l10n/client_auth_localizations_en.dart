// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientAuthLocalizationsEn extends ClientAuthLocalizations {
  ClientAuthLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get authTitle => 'Sign in';

  @override
  String get authPhoneHeadline => 'Enter your phone number';

  @override
  String get authPhoneDescription => 'We will send you a 6-digit code by SMS.';

  @override
  String get authPhoneLabel => 'Phone number';

  @override
  String get authPhonePlaceholder => '777 000 00 00';

  @override
  String get authPhoneInvalid => 'Enter the full phone number';

  @override
  String get authCountryTitle => 'Country';

  @override
  String get authGetCode => 'Get code';

  @override
  String get authCodeTitle => 'Enter the code';

  @override
  String authCodeSentTo(String phone) {
    return 'We sent a 6-digit code to $phone';
  }

  @override
  String get authCodeLabel => 'Code from the SMS';

  @override
  String get authCodeSubmit => 'Continue';

  @override
  String authCodeWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wrong code. $count attempts left.',
      one: 'Wrong code. 1 attempt left.',
      zero: 'Wrong code. No attempts left.',
    );
    return '$_temp0';
  }

  @override
  String get authCodeWrongNoCount => 'Wrong code.';

  @override
  String get authCodeExpired => 'The code has expired. Request a new one.';

  @override
  String get authCodeInvalidated =>
      'Too many wrong attempts. Request a new code.';

  @override
  String get authResend => 'Send the code again';

  @override
  String authResendIn(String time) {
    return 'Send again in $time';
  }

  @override
  String get authDeliveryFailed =>
      'We could not send the code. Try again later.';

  @override
  String get authLimitTitle => 'Too many attempts';

  @override
  String authLimitNumberMessage(String time) {
    return 'This number has reached the limit of codes. You can request a new code at $time.';
  }

  @override
  String authLimitDeviceMessage(String time) {
    return 'This device has requested too many codes. You can request a new code at $time.';
  }

  @override
  String authLimitTooEarlyMessage(String time) {
    return 'A new code can be requested at $time.';
  }

  @override
  String authLimitTimer(String time) {
    return 'Retry in $time';
  }

  @override
  String get authLimitReady => 'You can request a new code';

  @override
  String get authLimitRetry => 'Retry';

  @override
  String get authLimitBack => 'Back to the phone number';

  @override
  String get authRegistrationTitle => 'Registration is coming next';

  @override
  String get authRegistrationDescription =>
      'This number has no Kezin account yet. Creating an account will be added in the next version of the app.';

  @override
  String get authRegistrationBack => 'Back to the app';
}
