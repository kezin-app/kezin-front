// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_feed_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientFeedLocalizationsRu extends ClientFeedLocalizations {
  ClientFeedLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String onboardingTitle(String appName) {
    return 'Добро пожаловать в приложение $appName';
  }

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
  String get nearYouExplanationTitle => 'Показать встречи рядом?';

  @override
  String get nearYouExplanationBody =>
      'Приложение использует ваше примерное местоположение только для того, чтобы показывать ближайшие встречи выше. Местоположение остаётся на телефоне и не сохраняется.';

  @override
  String get nearYouExplanationAllow => 'Разрешить';

  @override
  String get nearYouExplanationNotNow => 'Не сейчас';

  @override
  String get districtPickerTitle => 'Выберите район';

  @override
  String get districtPickerDescription =>
      'Встречи этого района будут выше в ленте.';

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
      'В ленте показаны встречи всего города.';

  @override
  String get nearYouSettingsTitle => 'Геолокация для приложения выключена';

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
  String get feedEnd => 'На сейчас это всё';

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
  String get feedModeTitle => 'Лента без персонализации';

  @override
  String get feedModeDescription => 'Только по времени, без учёта интересов';

  @override
  String get filtersButton => 'Фильтры';

  @override
  String filtersButtonCount(int count) {
    return 'Фильтры ($count)';
  }

  @override
  String get filtersSheetTitle => 'Фильтры';

  @override
  String get filtersCityTitle => 'Город';

  @override
  String get filtersInterestsTitle => 'Интересы';

  @override
  String get filtersDateTitle => 'Когда';

  @override
  String get filtersDateToday => 'Сегодня';

  @override
  String get filtersDateTomorrow => 'Завтра';

  @override
  String get filtersDateWeekend => 'Выходные';

  @override
  String get filtersDateCustom => 'Свои даты';

  @override
  String filtersDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get filtersDateRangeTitle => 'Выберите даты';

  @override
  String get filtersDateRangeApply => 'Применить';

  @override
  String get filtersDateRangeCancel => 'Отмена';

  @override
  String get filtersLanguageTitle => 'Язык встречи';

  @override
  String get filtersLanguageHelper => 'Можно выбрать несколько';

  @override
  String get filtersLanguageKk => 'Казахский';

  @override
  String get filtersLanguageRu => 'Русский';

  @override
  String get filtersLanguageEn => 'Английский';

  @override
  String get filtersFreeSeatsTitle => 'Места';

  @override
  String get filtersFreeSeatsLabel => 'Есть свободные места';

  @override
  String get filtersFreeSeatsDescription =>
      'Скроем встречи без свободных мест.';

  @override
  String get filtersReset => 'Сбросить';

  @override
  String get filtersApply => 'Показать встречи';

  @override
  String filtersApplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Показать $count встречи',
      many: 'Показать $count встреч',
      few: 'Показать $count встречи',
      one: 'Показать $count встречу',
    );
    return '$_temp0';
  }

  @override
  String get filtersErrorTitle => 'Не удалось загрузить фильтры';

  @override
  String get filtersChipFreeSeats => 'Есть свободные места';

  @override
  String get filtersChipCity => 'Город';

  @override
  String get filtersChipInterest => 'Интерес';

  @override
  String get feedFilteredEmptyTitle => 'Нет встреч по вашим фильтрам';

  @override
  String get feedFilteredEmptyDescription =>
      'Измените фильтры или сбросьте их.';

  @override
  String get feedFiltersReset => 'Сбросить фильтры';

  @override
  String get searchPlaceholder => 'Найти встречу, место или занятие';

  @override
  String get searchCancel => 'Отмена';

  @override
  String get searchRecentTitle => 'Недавние запросы';

  @override
  String get searchClearHistory => 'Очистить историю';

  @override
  String get searchFrequentTitle => 'Частые запросы';

  @override
  String get searchFrequentKokZhailau => 'Кок-Жайляу';

  @override
  String get searchFrequentMedeu => 'Медеу';

  @override
  String get searchFrequentHike => 'Поход';

  @override
  String get searchFrequentVolleyball => 'Волейбол';

  @override
  String get searchFrequentBoardGames => 'Настолки';

  @override
  String get searchFrequentRun => 'Пробежка';

  @override
  String get searchFrequentYoga => 'Йога';

  @override
  String get searchFrequentEnglish => 'Английский';

  @override
  String get searchEmptyTitle => 'Ничего не найдено';

  @override
  String get searchEmptyDescription => 'Попробуйте другие слова.';

  @override
  String get searchEmptyFilteredDescription =>
      'Попробуйте другие слова или сбросьте фильтры.';

  @override
  String get searchClear => 'Очистить поиск';

  @override
  String get feedCreateEvent => 'Создать встречу';

  @override
  String get feedWidenFilters => 'Расширить фильтры';

  @override
  String get feedFewTitle => 'Пока мало встреч';

  @override
  String get feedFewDescription =>
      'Создайте свою или расширьте фильтры, чтобы увидеть больше.';

  @override
  String get feedBeFirstTitle => 'Будьте первым';

  @override
  String get feedBeFirstDescription =>
      'В вашем городе пока нет ближайших встреч. Создайте первую, и другие смогут присоединиться.';

  @override
  String get popularPlacesTitle => 'Популярные места';

  @override
  String get popularPlacesNoEvents => 'Пока нет встреч';

  @override
  String get feedSaveFailedAdd =>
      'Не удалось сохранить встречу. Попробуйте ещё раз.';

  @override
  String get feedSaveFailedRemove =>
      'Не удалось убрать встречу из сохранённых. Попробуйте ещё раз.';

  @override
  String get feedGreetingMorning => 'Доброе утро';

  @override
  String get feedGreetingDay => 'Добрый день';

  @override
  String get feedGreetingEvening => 'Добрый вечер';

  @override
  String get feedGreetingNight => 'Доброй ночи';

  @override
  String get feedTitleUser => 'Куда сходим сегодня?';

  @override
  String get feedTitleGuest => 'Найдите своих людей офлайн';

  @override
  String get feedChipForYou => 'Для вас';

  @override
  String get feedChipAll => 'Все';

  @override
  String get feedAll => 'Все';

  @override
  String get popularPlacesSubtitle => 'Куда чаще всего зовут встречаться';

  @override
  String popularPlacesEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count встречи',
      many: '$count встреч',
      few: '$count встречи',
      one: '$count встреча',
    );
    return '$_temp0';
  }

  @override
  String get feedNearYouTitle => 'Рядом с вами';

  @override
  String feedNearYouDistrict(String district) {
    return '$district · приблизительно';
  }

  @override
  String get feedNearYouPoint => 'По приблизительному местоположению';

  @override
  String get feedNearYouNothing => 'Покажем встречи в вашем районе';

  @override
  String get feedNearYouChange => 'Сменить район';

  @override
  String get feedNearYouShow => 'Показать';

  @override
  String get feedNearYouApplied => 'Показываем встречи рядом';

  @override
  String get feedModeEnabled => 'Лента без персонализации включена';

  @override
  String get feedModeBannerTitle => 'Лента по времени';

  @override
  String get feedModeBannerMessage =>
      'Без учёта интересов и действий — только город и район.';

  @override
  String get feedModeBannerAction => 'Вернуть мою ленту';

  @override
  String get feedEndDescription =>
      'Не нашли своё? Соберите людей сами — это займёт минуту.';

  @override
  String feedGreetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }
}
