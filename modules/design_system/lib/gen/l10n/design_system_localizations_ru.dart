// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'design_system_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class DesignSystemLocalizationsRu extends DesignSystemLocalizations {
  DesignSystemLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String countryDialCodeOption(String dialCode, String countryCode) {
    return '$dialCode ($countryCode)';
  }

  @override
  String get appleButtonSignIn => 'Вход с Apple';

  @override
  String get appleButtonSignUp => 'Регистрация с Apple';

  @override
  String get appleButtonContinue => 'Продолжить с Apple';

  @override
  String get googleButtonSignIn => 'Войти через Google';

  @override
  String get googleButtonSignUp => 'Зарегистрироваться через Google';

  @override
  String get googleButtonContinue => 'Продолжить через Google';

  @override
  String get actionLoading => 'Загрузка';
}
