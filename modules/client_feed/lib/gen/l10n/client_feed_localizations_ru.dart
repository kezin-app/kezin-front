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

  @override
  String get feedTimeGroupToday => 'Сегодня';

  @override
  String get feedTimeGroupTomorrow => 'Завтра';

  @override
  String get feedTimeGroupThisWeekend => 'На выходных';

  @override
  String get feedTimeGroupLater => 'Позже';

  @override
  String get feedEnd => 'Пока всё';

  @override
  String get feedRetry => 'Повторить';

  @override
  String get feedLoadingTitle => 'Загружаем встречи';

  @override
  String get feedLoadingDescription => 'Одну секунду.';

  @override
  String get feedErrorTitle => 'Не удалось загрузить ленту';

  @override
  String get feedOfflineTitle => 'Нет подключения';

  @override
  String get feedOfflineDescription =>
      'Подключитесь к интернету и повторите попытку.';

  @override
  String get feedRateLimitedTitle => 'Слишком много запросов';

  @override
  String get feedRateLimitedDescription => 'Повторите через минуту.';

  @override
  String get feedEmptyTitle => 'Встреч пока нет';

  @override
  String get feedEmptyDescription => 'Новые встречи появятся здесь.';

  @override
  String get feedOfflineBanner =>
      'Нет подключения. Показаны последние загруженные встречи.';

  @override
  String get feedRefreshFailed => 'Не удалось обновить ленту';

  @override
  String get feedLoadMoreFailed => 'Не удалось загрузить ещё встречи';

  @override
  String feedCardSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count места',
      many: 'Осталось $count мест',
      few: 'Осталось $count места',
      one: 'Остался $count место',
    );
    return '$_temp0';
  }

  @override
  String get feedCardWaitlist => 'Лист ожидания';

  @override
  String get feedCardGoing => 'Вы идёте';

  @override
  String get feedCardRequested => 'Заявка отправлена';

  @override
  String feedCardWaitlistPosition(int position) {
    return 'Лист ожидания: №$position';
  }

  @override
  String get feedCardCancelled => 'Отменена';

  @override
  String feedCardParticipants(int participants, int capacity) {
    return 'Идёт $participants из $capacity';
  }

  @override
  String feedCardOrganizerStats(int count, String rate) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count встречи',
      many: '$count встреч',
      few: '$count встречи',
      one: '$count встреча',
    );
    return '$_temp0 · явка $rate';
  }

  @override
  String feedCardAttendanceValue(int percent) {
    return '$percent %';
  }

  @override
  String get feedCardAttendanceNone => '—';

  @override
  String get feedCardCommercial => 'Коммерческий';

  @override
  String feedCardOrganizerHint(String name) {
    return 'Организатор: $name';
  }

  @override
  String get feedModeTitle => 'Лента без персонализации';

  @override
  String get feedModeDescription =>
      'Показывать события по времени начала, не учитывая ваши интересы.';
}
