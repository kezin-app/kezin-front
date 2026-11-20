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

  @override
  String get fieldClear => 'Очистить';

  @override
  String get passwordShow => 'Показать пароль';

  @override
  String get passwordHide => 'Скрыть пароль';

  @override
  String get numberIncrease => 'Увеличить';

  @override
  String get numberDecrease => 'Уменьшить';

  @override
  String get phoneCountryCode => 'Код страны';

  @override
  String get countryKazakhstan => 'Казахстан';

  @override
  String get countryRussia => 'Россия';

  @override
  String get countryUnitedStates => 'США';

  @override
  String get countryUnitedKingdom => 'Великобритания';

  @override
  String fieldCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get searchClear => 'Очистить поиск';

  @override
  String get searchRemoveRecent => 'Удалить из истории';

  @override
  String chipRemove(String label) {
    return 'Удалить: $label';
  }

  @override
  String galleryCounter(int current, int total) {
    return '$current из $total';
  }

  @override
  String get galleryPrevious => 'Предыдущее изображение';

  @override
  String get galleryNext => 'Следующее изображение';

  @override
  String get imageEmpty => 'Нет изображения';

  @override
  String get imageError => 'Не удалось загрузить';

  @override
  String get feedbackClose => 'Закрыть';

  @override
  String get pickerPreviousMonth => 'Предыдущий месяц';

  @override
  String get pickerNextMonth => 'Следующий месяц';

  @override
  String get pickerToday => 'Сегодня';

  @override
  String get pickerRangeStart => 'Начало периода';

  @override
  String get pickerRangeEnd => 'Конец периода';

  @override
  String get pickerInRange => 'В периоде';

  @override
  String get timePickerHours => 'Часы';

  @override
  String get timePickerMinutes => 'Минуты';

  @override
  String get imageViewerLoading => 'Загружаем фотографию…';

  @override
  String get imageViewerErrorDescription =>
      'Проверьте подключение к интернету и откройте фотографию ещё раз.';
}
