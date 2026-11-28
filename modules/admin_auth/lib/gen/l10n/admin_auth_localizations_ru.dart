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

  @override
  String get passwordSetupTitle => 'Задайте пароль';

  @override
  String get passwordSetupDescription =>
      'Вы будете входить в панель администратора по электронной почте и этому паролю.';

  @override
  String get passwordSetupPasswordLabel => 'Новый пароль';

  @override
  String get passwordSetupPasswordHelper => 'Не менее 12 символов.';

  @override
  String get passwordSetupConfirmationLabel => 'Повторите пароль';

  @override
  String get passwordSetupSubmit => 'Задать пароль';

  @override
  String get passwordSetupErrorTooShort => 'Используйте не менее 12 символов.';

  @override
  String get passwordSetupErrorTooLong =>
      'Пароль слишком длинный. Используйте меньше символов.';

  @override
  String get passwordSetupErrorMismatch => 'Пароли не совпадают.';

  @override
  String get passwordSetupErrorTooWeak =>
      'Этот пароль легко подобрать. Выберите другой.';

  @override
  String get passwordSetupErrorGeneric =>
      'Не удалось задать пароль. Попробуйте ещё раз.';

  @override
  String get passwordSetupLinkInvalidTitle => 'Ссылка больше не действует';

  @override
  String get passwordSetupLinkInvalidDescription =>
      'Ссылка для создания пароля уже использована или старше 72 часов. Попросите администратора прислать новую ссылку.';

  @override
  String get passwordSetupGoToSignIn => 'Перейти ко входу';

  @override
  String get passwordSetupSuccess =>
      'Пароль задан. Войдите с электронной почтой и новым паролем.';

  @override
  String get authSessionEndedIdle =>
      'Вы вышли из системы после 30 минут бездействия.';

  @override
  String get authSessionEndedRevoked => 'Ваш сеанс завершён. Войдите снова.';
}
