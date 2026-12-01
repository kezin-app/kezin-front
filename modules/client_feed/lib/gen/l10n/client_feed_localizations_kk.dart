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
}
