// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientAuthLocalizationsRu extends ClientAuthLocalizations {
  ClientAuthLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get authTitle => 'Вход';

  @override
  String get authPhoneHeadline => 'Введите номер телефона';

  @override
  String get authPhoneDescription => 'Мы отправим 6-значный код в SMS.';

  @override
  String get authPhoneLabel => 'Номер телефона';

  @override
  String get authPhonePlaceholder => '777 000 00 00';

  @override
  String get authPhoneInvalid => 'Введите номер полностью';

  @override
  String get authCountryTitle => 'Страна';

  @override
  String get authGetCode => 'Получить код';

  @override
  String get authCodeTitle => 'Введите код';

  @override
  String authCodeSentTo(String phone) {
    return 'Мы отправили 6-значный код на $phone';
  }

  @override
  String get authCodeLabel => 'Код из SMS';

  @override
  String get authCodeSubmit => 'Продолжить';

  @override
  String authCodeWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Неверный код. Осталось $count попыток.',
      few: 'Неверный код. Осталось $count попытки.',
      one: 'Неверный код. Осталась $count попытка.',
      zero: 'Неверный код. Попыток не осталось.',
    );
    return '$_temp0';
  }

  @override
  String get authCodeWrongNoCount => 'Неверный код.';

  @override
  String get authCodeExpired => 'Срок действия кода истёк. Запросите новый.';

  @override
  String get authCodeInvalidated =>
      'Слишком много неверных попыток. Запросите новый код.';

  @override
  String get authResend => 'Отправить код повторно';

  @override
  String authResendIn(String time) {
    return 'Отправить повторно через $time';
  }

  @override
  String get authDeliveryFailed =>
      'Не удалось отправить код. Попробуйте позже.';

  @override
  String get authLimitTitle => 'Слишком много попыток';

  @override
  String authLimitNumberMessage(String time) {
    return 'Для этого номера исчерпан лимит кодов. Новый код можно запросить в $time.';
  }

  @override
  String authLimitDeviceMessage(String time) {
    return 'С этого устройства запрошено слишком много кодов. Новый код можно запросить в $time.';
  }

  @override
  String authLimitTooEarlyMessage(String time) {
    return 'Новый код можно запросить в $time.';
  }

  @override
  String authLimitTimer(String time) {
    return 'Повторить через $time';
  }

  @override
  String get authLimitReady => 'Можно запросить новый код';

  @override
  String get authLimitRetry => 'Повторить';

  @override
  String get authLimitBack => 'Назад к вводу номера';

  @override
  String get authRegistrationTitle => 'Регистрация появится скоро';

  @override
  String get authRegistrationDescription =>
      'У этого номера ещё нет аккаунта в Kezin. Создание аккаунта появится в следующей версии приложения.';

  @override
  String get authRegistrationBack => 'Вернуться в приложение';
}
