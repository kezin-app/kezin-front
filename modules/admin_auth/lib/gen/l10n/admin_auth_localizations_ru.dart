// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AdminAuthLocalizationsRu extends AdminAuthLocalizations {
  AdminAuthLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get authTitle => 'Вход';

  @override
  String get authEmailLabel => 'Электронная почта';

  @override
  String get authPasswordLabel => 'Пароль';

  @override
  String get authSubmit => 'Войти';

  @override
  String get authErrorCredentialsInvalid =>
      'Неверная электронная почта или пароль.';

  @override
  String authErrorAccountLocked(String time) {
    return 'Слишком много неудачных попыток. Вход заблокирован до $time.';
  }

  @override
  String get authErrorAccountLockedNoTime =>
      'Слишком много неудачных попыток. Вход временно заблокирован, попробуйте позже.';

  @override
  String get authErrorAccountDisabled =>
      'Эта учётная запись отключена. Обратитесь к администратору.';

  @override
  String get authErrorAccountSuspended => 'Эта учётная запись приостановлена.';

  @override
  String get authErrorRateLimited =>
      'Слишком много попыток входа. Подождите минуту и попробуйте снова.';

  @override
  String get authErrorGeneric => 'Не удалось войти. Попробуйте ещё раз.';
}
