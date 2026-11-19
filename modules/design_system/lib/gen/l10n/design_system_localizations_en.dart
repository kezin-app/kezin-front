// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'design_system_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class DesignSystemLocalizationsEn extends DesignSystemLocalizations {
  DesignSystemLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String countryDialCodeOption(String dialCode, String countryCode) {
    return '$dialCode ($countryCode)';
  }

  @override
  String get appleButtonSignIn => 'Sign in with Apple';

  @override
  String get appleButtonSignUp => 'Sign up with Apple';

  @override
  String get appleButtonContinue => 'Continue with Apple';

  @override
  String get googleButtonSignIn => 'Sign in with Google';

  @override
  String get googleButtonSignUp => 'Sign up with Google';

  @override
  String get googleButtonContinue => 'Continue with Google';

  @override
  String get actionLoading => 'Loading';
}
