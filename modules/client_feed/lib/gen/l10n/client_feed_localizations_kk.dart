// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_feed_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientFeedLocalizationsKk extends ClientFeedLocalizations {
  ClientFeedLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String onboardingTitle(String appName) {
    return '$appName қолданбасына қош келдіңіз';
  }

  @override
  String get onboardingDescription =>
      'Қаланы және ұнайтын нәрселерді таңдаңыз, лента сізге бейімделеді. Мұны өткізіп жіберуге болады. Таңдау осы телефонда қалады, аккаунт қажет емес.';

  @override
  String get onboardingCityLabel => 'Қала';

  @override
  String get onboardingInterestsTitle => 'Қызығушылықтар';

  @override
  String get onboardingContinue => 'Жалғастыру';

  @override
  String get onboardingSkip => 'Өткізіп жіберу';

  @override
  String get onboardingRetry => 'Қайталау';

  @override
  String get onboardingLoadingTitle => 'Жүктелуде';

  @override
  String get onboardingOfflineTitle => 'Байланыс жоқ';

  @override
  String get onboardingErrorTitle => 'Нұсқаларды жүктеу мүмкін болмады';

  @override
  String get onboardingLoadingDescription => 'Бір сәт.';

  @override
  String get nearYouExplanationTitle => 'Жақын іс-шараларды көрсету керек пе?';

  @override
  String get nearYouExplanationBody =>
      'Қолданба шамамен орналасқан жеріңізді тек жақын іс-шараларды жоғары көрсету үшін қолданады. Орналасқан жер телефонда қалады және сақталмайды.';

  @override
  String get nearYouExplanationAllow => 'Рұқсат ету';

  @override
  String get nearYouExplanationNotNow => 'Қазір емес';

  @override
  String get districtPickerTitle => 'Ауданды таңдаңыз';

  @override
  String get districtPickerDescription =>
      'Осы аудандағы іс-шаралар лентада жоғары тұрады.';

  @override
  String get districtPickerLoading => 'Аудандар жүктелуде';

  @override
  String get districtPickerRetry => 'Қайталау';

  @override
  String get districtPickerOfflineTitle => 'Байланыс жоқ';

  @override
  String get districtPickerErrorTitle => 'Аудандарды жүктеу мүмкін болмады';

  @override
  String get districtPickerEmptyTitle => 'Әзірге аудандар жоқ';

  @override
  String get districtPickerEmptyDescription =>
      'Лентада бүкіл қаланың іс-шаралары көрсетіледі.';

  @override
  String get nearYouSettingsTitle => 'Қолданба үшін геолокация өшірулі';

  @override
  String get nearYouSettingsMessage =>
      'Таңдалған аудан қолданылады. Орналасқан жеріңізді қолдану үшін оны баптауда қосыңыз.';

  @override
  String get nearYouSettingsOpen => 'Баптауды ашу';

  @override
  String get feedTimeGroupToday => 'Бүгін';

  @override
  String get feedTimeGroupTomorrow => 'Ертең';

  @override
  String get feedTimeGroupThisWeekend => 'Демалыс күндері';

  @override
  String get feedTimeGroupLater => 'Кейінірек';

  @override
  String get feedEnd => 'Әзірге осымен болды';

  @override
  String get feedRetry => 'Қайталау';

  @override
  String get feedLoadingTitle => 'Кездесулер жүктелуде';

  @override
  String get feedLoadingDescription => 'Бір сәт.';

  @override
  String get feedErrorTitle => 'Лентаны жүктеу мүмкін болмады';

  @override
  String get feedOfflineTitle => 'Байланыс жоқ';

  @override
  String get feedOfflineDescription => 'Интернетке қосылып, қайталап көріңіз.';

  @override
  String get feedRateLimitedTitle => 'Сұраныс тым көп';

  @override
  String get feedRateLimitedDescription => 'Бір минуттан кейін қайталаңыз.';

  @override
  String get feedEmptyTitle => 'Әзірге кездесулер жоқ';

  @override
  String get feedEmptyDescription => 'Жаңа кездесулер осында пайда болады.';

  @override
  String get feedOfflineBanner =>
      'Байланыс жоқ. Соңғы жүктелген кездесулер көрсетілді.';

  @override
  String get feedRefreshFailed => 'Лентаны жаңарту мүмкін болмады';

  @override
  String get feedLoadMoreFailed => 'Қосымша кездесулерді жүктеу мүмкін болмады';

  @override
  String feedCardSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count орын қалды',
      one: '$count орын қалды',
    );
    return '$_temp0';
  }

  @override
  String get feedCardWaitlist => 'Күту тізімі';

  @override
  String get feedCardGoing => 'Сіз барасыз';

  @override
  String get feedCardRequested => 'Өтінім жіберілді';

  @override
  String feedCardWaitlistPosition(int position) {
    return 'Күту тізімі: №$position';
  }

  @override
  String get feedCardCancelled => 'Күші жойылды';

  @override
  String feedCardParticipants(int participants, int capacity) {
    return '$capacity адамның $participants барады';
  }

  @override
  String feedCardOrganizerStats(int count, String rate) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кездесу',
      one: '$count кездесу',
    );
    return '$_temp0 · келу $rate';
  }

  @override
  String feedCardAttendanceValue(int percent) {
    return '$percent %';
  }

  @override
  String get feedCardAttendanceNone => '—';

  @override
  String get feedCardCommercial => 'Коммерциялық';

  @override
  String get feedModeTitle => 'Жекелендірілмеген лента';

  @override
  String get feedModeDescription => 'Тек уақыт бойынша, қызығушылықтарсыз';

  @override
  String get filtersButton => 'Сүзгілер';

  @override
  String filtersButtonCount(int count) {
    return 'Сүзгілер ($count)';
  }

  @override
  String get filtersSheetTitle => 'Сүзгілер';

  @override
  String get filtersCityTitle => 'Қала';

  @override
  String get filtersInterestsTitle => 'Қызығушылықтар';

  @override
  String get filtersDateTitle => 'Қашан';

  @override
  String get filtersDateToday => 'Бүгін';

  @override
  String get filtersDateTomorrow => 'Ертең';

  @override
  String get filtersDateWeekend => 'Демалыс күндері';

  @override
  String get filtersDateCustom => 'Өз күндерім';

  @override
  String filtersDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get filtersDateRangeTitle => 'Күндерді таңдаңыз';

  @override
  String get filtersDateRangeApply => 'Қолдану';

  @override
  String get filtersDateRangeCancel => 'Бас тарту';

  @override
  String get filtersLanguageTitle => 'Кездесу тілі';

  @override
  String get filtersLanguageHelper => 'Бірнешеуін таңдауға болады';

  @override
  String get filtersLanguageKk => 'Қазақша';

  @override
  String get filtersLanguageRu => 'Орысша';

  @override
  String get filtersLanguageEn => 'Ағылшынша';

  @override
  String get filtersFreeSeatsTitle => 'Орындар';

  @override
  String get filtersFreeSeatsLabel => 'Бос орындар бар';

  @override
  String get filtersFreeSeatsDescription =>
      'Бос орны жоқ кездесулер жасырылады.';

  @override
  String get filtersReset => 'Қалпына келтіру';

  @override
  String get filtersApply => 'Кездесулерді көрсету';

  @override
  String filtersApplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кездесуді көрсету',
      one: '$count кездесуді көрсету',
    );
    return '$_temp0';
  }

  @override
  String get filtersErrorTitle => 'Сүзгілерді жүктеу мүмкін болмады';

  @override
  String get filtersChipFreeSeats => 'Бос орындар бар';

  @override
  String get filtersChipCity => 'Қала';

  @override
  String get filtersChipInterest => 'Қызығушылық';

  @override
  String get feedFilteredEmptyTitle => 'Сүзгілеріңізге сай кездесу жоқ';

  @override
  String get feedFilteredEmptyDescription =>
      'Сүзгілерді өзгертіңіз немесе қалпына келтіріңіз.';

  @override
  String get feedFiltersReset => 'Сүзгілерді қалпына келтіру';

  @override
  String get searchPlaceholder => 'Кездесу, орын немесе іс табу';

  @override
  String get searchCancel => 'Бас тарту';

  @override
  String get searchRecentTitle => 'Соңғы сұраныстар';

  @override
  String get searchClearHistory => 'Тарихты тазалау';

  @override
  String get searchFrequentTitle => 'Жиі сұраныстар';

  @override
  String get searchFrequentKokZhailau => 'Көк-Жайлау';

  @override
  String get searchFrequentMedeu => 'Медеу';

  @override
  String get searchFrequentHike => 'Жорық';

  @override
  String get searchFrequentVolleyball => 'Волейбол';

  @override
  String get searchFrequentBoardGames => 'Үстел ойындары';

  @override
  String get searchFrequentRun => 'Жүгіру';

  @override
  String get searchFrequentYoga => 'Йога';

  @override
  String get searchFrequentEnglish => 'Ағылшын';

  @override
  String get searchEmptyTitle => 'Ештеңе табылмады';

  @override
  String get searchEmptyDescription => 'Басқа сөздерді қолданып көріңіз.';

  @override
  String get searchEmptyFilteredDescription =>
      'Басқа сөздерді қолданып көріңіз немесе сүзгілерді қалпына келтіріңіз.';

  @override
  String get searchClear => 'Іздеуді тазалау';

  @override
  String get feedCreateEvent => 'Кездесу құру';

  @override
  String get feedWidenFilters => 'Сүзгілерді кеңейту';

  @override
  String get feedFewTitle => 'Кездесулер әлі аз';

  @override
  String get feedFewDescription =>
      'Өзіңіздікін құрыңыз немесе көбірек көру үшін сүзгілерді кеңейтіңіз.';

  @override
  String get feedBeFirstTitle => 'Бірінші болыңыз';

  @override
  String get feedBeFirstDescription =>
      'Қалаңызда жақын арада кездесулер әлі жоқ. Біріншісін құрыңыз, басқалар қосыла алады.';

  @override
  String get popularPlacesTitle => 'Танымал орындар';

  @override
  String get popularPlacesNoEvents => 'Кездесулер әлі жоқ';

  @override
  String get feedSaveFailedAdd =>
      'Іс-шараны сақтау мүмкін болмады. Қайталап көріңіз.';

  @override
  String get feedSaveFailedRemove =>
      'Іс-шараны сақталғандардан алып тастау мүмкін болмады. Қайталап көріңіз.';

  @override
  String get feedGreetingMorning => 'Қайырлы таң';

  @override
  String get feedGreetingDay => 'Қайырлы күн';

  @override
  String get feedGreetingEvening => 'Қайырлы кеш';

  @override
  String get feedGreetingNight => 'Қайырлы түн';

  @override
  String get feedTitleUser => 'Бүгін қайда барамыз?';

  @override
  String get feedTitleGuest => 'Өз адамдарыңызды офлайн табыңыз';

  @override
  String get feedChipForYou => 'Сіз үшін';

  @override
  String get feedChipAll => 'Барлығы';

  @override
  String get feedAll => 'Барлығы';

  @override
  String get popularPlacesSubtitle => 'Көбіне қайда кездесуге шақырады';

  @override
  String popularPlacesEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кездесу',
      one: '$count кездесу',
    );
    return '$_temp0';
  }

  @override
  String get feedNearYouTitle => 'Сізге жақын';

  @override
  String feedNearYouDistrict(String district) {
    return '$district · шамамен';
  }

  @override
  String get feedNearYouPoint => 'Шамамен орналасқан жеріңіз бойынша';

  @override
  String get feedNearYouNothing => 'Ауданыңыздағы кездесулерді көрсетеміз';

  @override
  String get feedNearYouChange => 'Ауданды өзгерту';

  @override
  String get feedNearYouShow => 'Көрсету';

  @override
  String get feedNearYouApplied => 'Жақын кездесулерді көрсетудеміз';

  @override
  String get feedModeEnabled => 'Жекелендірілмеген лента қосылды';

  @override
  String get feedModeBannerTitle => 'Уақыт бойынша лента';

  @override
  String get feedModeBannerMessage =>
      'Қызығушылықтар мен әрекеттерді ескермей — тек қала мен аудан.';

  @override
  String get feedModeBannerAction => 'Менің лентамды қайтару';

  @override
  String get feedEndDescription =>
      'Өзіңізге керегін таппадыңыз ба? Адамдарды өзіңіз жинаңыз — бір минут жеткілікті.';

  @override
  String feedGreetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }
}
