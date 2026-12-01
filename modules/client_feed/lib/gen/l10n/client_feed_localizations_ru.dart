// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_feed_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientFeedLocalizationsRu extends ClientFeedLocalizations {
  ClientFeedLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get onboardingTitle => 'Добро пожаловать в Kezin';

  @override
  String get onboardingDescription =>
      'Выберите город и то, что вам нравится, и лента подстроится. Это можно пропустить. Выбор остаётся на этом телефоне, аккаунт не нужен.';

  @override
  String get onboardingCityLabel => 'Город';

  @override
  String get onboardingInterestsTitle => 'Интересы';

  @override
  String get onboardingContinue => 'Продолжить';

  @override
  String get onboardingSkip => 'Пропустить';

  @override
  String get onboardingRetry => 'Повторить';

  @override
  String get onboardingLoadingTitle => 'Загрузка';

  @override
  String get onboardingOfflineTitle => 'Нет подключения';

  @override
  String get onboardingErrorTitle => 'Не удалось загрузить варианты';

  @override
  String get onboardingLoadingDescription => 'Минуту.';

  @override
  String get nearYouExplanationTitle => 'Показать события рядом?';

  @override
  String get nearYouExplanationBody =>
      'Kezin использует ваше примерное местоположение только для того, чтобы показывать ближайшие события выше. Оно остаётся на телефоне и не сохраняется.';

  @override
  String get nearYouExplanationAllow => 'Разрешить';

  @override
  String get nearYouExplanationNotNow => 'Не сейчас';

  @override
  String get districtPickerTitle => 'Выберите район';

  @override
  String get districtPickerDescription =>
      'События этого района будут выше в ленте.';

  @override
  String get districtPickerLoading => 'Загружаем районы';

  @override
  String get districtPickerRetry => 'Повторить';

  @override
  String get districtPickerOfflineTitle => 'Нет соединения';

  @override
  String get districtPickerErrorTitle => 'Не удалось загрузить районы';

  @override
  String get districtPickerEmptyTitle => 'Районов пока нет';

  @override
  String get districtPickerEmptyDescription =>
      'В ленте показаны события всего города.';

  @override
  String get nearYouSettingsTitle => 'Геолокация для Kezin выключена';

  @override
  String get nearYouSettingsMessage =>
      'Используется выбранный район. Чтобы использовать ваше местоположение, включите его в настройках.';

  @override
  String get nearYouSettingsOpen => 'Открыть настройки';
}
