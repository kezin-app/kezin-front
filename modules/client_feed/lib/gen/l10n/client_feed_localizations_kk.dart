// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_feed_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientFeedLocalizationsKk extends ClientFeedLocalizations {
  ClientFeedLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get onboardingTitle => 'Kezin-ге қош келдіңіз';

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
      'Kezin шамамен орналасқан жеріңізді тек жақын іс-шараларды жоғары көрсету үшін қолданады. Ол телефонда қалады және сақталмайды.';

  @override
  String get nearYouExplanationAllow => 'Рұқсат ету';

  @override
  String get nearYouExplanationNotNow => 'Қазір емес';

  @override
  String get districtPickerTitle => 'Ауданды таңдаңыз';

  @override
  String get districtPickerDescription =>
      'Осы аудандағы іс-шаралар таспада жоғары тұрады.';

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
      'Таспада бүкіл қаланың іс-шаралары көрсетіледі.';

  @override
  String get nearYouSettingsTitle => 'Kezin үшін геолокация өшірулі';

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
  String feedCardOrganizerHint(String name) {
    return 'Ұйымдастырушы: $name';
  }

  @override
  String get feedModeTitle => 'Жекелендірілмеген лента';

  @override
  String get feedModeDescription =>
      'Іс-шараларды басталу уақыты бойынша, қызығушылықтарыңызды ескермей көрсету.';
}
