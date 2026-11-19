// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'design_system_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class DesignSystemLocalizationsKk extends DesignSystemLocalizations {
  DesignSystemLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String countryDialCodeOption(String dialCode, String countryCode) {
    return '$dialCode ($countryCode)';
  }

  @override
  String get appleButtonSignIn => 'Apple арқылы кіру';

  @override
  String get appleButtonSignUp => 'Apple арқылы тіркелу';

  @override
  String get appleButtonContinue => 'Apple арқылы жалғастыру';

  @override
  String get googleButtonSignIn => 'Google арқылы кіру';

  @override
  String get googleButtonSignUp => 'Google арқылы тіркелу';

  @override
  String get googleButtonContinue => 'Google арқылы жалғастыру';

  @override
  String get actionLoading => 'Жүктелуде';
}
