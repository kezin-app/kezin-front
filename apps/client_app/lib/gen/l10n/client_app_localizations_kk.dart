// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientAppLocalizationsKk extends ClientAppLocalizations {
  ClientAppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get mainNavigationFeed => 'Лента';

  @override
  String get mainNavigationMyEvents => 'Менің кездесулерім';

  @override
  String get mainNavigationCreate => 'Құру';

  @override
  String get mainNavigationNotifications => 'Хабарландырулар';

  @override
  String get mainNavigationProfile => 'Профиль';

  @override
  String get myEventsPlaceholderTitle => 'Мұнда сіздің кездесулеріңіз болады';

  @override
  String get myEventsPlaceholderDescription =>
      'Сіз жазылған және өзіңіз өткізетін кездесулер осында пайда болады.';

  @override
  String get notificationsPlaceholderTitle => 'Әзірге хабарландыру жоқ';

  @override
  String get notificationsPlaceholderDescription =>
      'Мұнда кездесулеріңіздегі өзгерістер мен өтінімдерге жауаптар келеді.';

  @override
  String get registrationWallRegister => 'Тіркелу';

  @override
  String get registrationWallSignIn => 'Аккаунтыңыз бар ма? Кіру';

  @override
  String get myEventsWallTitle => 'Мұнда сіздің кездесулеріңіз болады';

  @override
  String get myEventsWallDescription =>
      'Тіркеліңіз — сіз жазылған кездесулер чаттарымен бірге осында пайда болады.';

  @override
  String get myEventsWallBenefitSignUps =>
      'Сіздің жазылуларыңыз бен кездесулеріңіз';

  @override
  String get myEventsWallBenefitChats => 'Кездесу чаттары';

  @override
  String get myEventsWallBenefitReminders =>
      'Еске салғыштар және қатысуды растау';

  @override
  String get notificationsWallTitle => 'Мұнда хабарландырулар болады';

  @override
  String get notificationsWallDescription =>
      'Тіркелгеннен кейін мұнда кездесулеріңіздегі өзгерістер, өтінімдер мен өтініштерге жауаптар келеді.';

  @override
  String get notificationsWallBenefitChanges =>
      'Кездесулеріңізді ауыстыру және болдырмау';

  @override
  String get notificationsWallBenefitReplies =>
      'Өтінімдер мен өтініштерге жауаптар';

  @override
  String get notificationsWallBenefitInvitations => 'Кездесуге шақырулар';

  @override
  String get profileWallTitle => 'Профиліңізді жасаңыз';

  @override
  String get profileWallDescription =>
      'Профильмен кездесулерге жазылып, өз кездесулеріңізді өткізе аласыз.';

  @override
  String get profileWallBenefitProfile =>
      'Мұқабасы мен қызығушылықтары бар профиль';

  @override
  String get profileWallBenefitEvents => 'Өз кездесулеріңізді құру';

  @override
  String get profileWallBenefitSettings =>
      'Баптаулар, келісімдер және деректер';

  @override
  String get profilePreferencesNotificationsAndSounds =>
      'Хабарландырулар мен дыбыстар';

  @override
  String get profilePreferencesAppearance => 'Сыртқы көрініс';

  @override
  String get profilePreferencesLanguage => 'Тіл';

  @override
  String get profilePreferencesDevices => 'Құрылғылар';

  @override
  String get profileSupportFaq => 'Жиі қойылатын сұрақтар';

  @override
  String get profileSupportSupport => 'Қолдау';

  @override
  String appVersionWithBuild(String version, String buildNumber) {
    return 'Нұсқа $version ($buildNumber)';
  }

  @override
  String appNameValue(String appName) {
    return 'Қолданба: $appName';
  }

  @override
  String appPackageNameValue(String packageName) {
    return 'Пакет: $packageName';
  }

  @override
  String appBuildNumberValue(String buildNumber) {
    return 'Жинақ нөмірі: $buildNumber';
  }

  @override
  String get profileAvatarRemoveDialogTitle => 'Аватарды жою керек пе?';

  @override
  String get profileAvatarRemoveDialogMessage =>
      'Қазіргі аватар профиліңізден жойылады.';

  @override
  String get profileAvatarActionRemove => 'Аватарды жою';

  @override
  String get profileAvatarRemovedSuccessMessage => 'Аватар сәтті жойылды';

  @override
  String get profileAvatarUpdatedSuccessMessage => 'Аватар сәтті жаңартылды';

  @override
  String get dismiss => 'Жабу';

  @override
  String get sessionLoadFailureTitle => 'Сессияны жүктеу мүмкін болмады';

  @override
  String get sessionLoadFailureMessage =>
      'Қосылымды тексеріп, әрекетті қайталаңыз.';

  @override
  String get retry => 'Қайталау';

  @override
  String get sessionExpiredTitle => 'Сессия мерзімі аяқталды';

  @override
  String get sessionExpiredDescription =>
      'Тоқтаған жерден жалғастыру үшін қайта кіріңіз.';

  @override
  String get sessionExpiredSignIn => 'Кіру';

  @override
  String get sessionExpiredNotNow => 'Қазір емес';

  @override
  String get sessionRevokedTitle => 'Сіз аккаунттан шықтыңыз';

  @override
  String get sessionRevokedDescription => 'Жалғастыру үшін қайта кіріңіз.';

  @override
  String get sessionRevokedOk => 'Түсінікті';

  @override
  String get appUpdateBannerTitle => 'Жаңа нұсқа қолжетімді';

  @override
  String get appUpdateAction => 'Жаңарту';

  @override
  String get appUpdateRequiredTitle => 'Қолданбаны жаңартыңыз';

  @override
  String get appUpdateRequiredDescription =>
      'Kezin-нің бұл нұсқасына қолдау көрсетілмейді. Жалғастыру үшін қолданбаны жаңартыңыз.';

  @override
  String get appUpdateStoreFailedDescription =>
      'Қолданбалар дүкенін ашу мүмкін болмады. Қайталап көріңіз немесе Kezin-ді дүкеннен өзіңіз табыңыз.';

  @override
  String maintenanceBannerTitle(String date, String start, String end) {
    return 'Жоспарлы жұмыстар $date $start–$end';
  }

  @override
  String maintenanceBannerTitleMultiDay(String start, String end) {
    return 'Жоспарлы жұмыстар $start – $end';
  }

  @override
  String maintenanceBlockingTitle(String end) {
    return 'Kezin $end дейін техникалық қызмет көрсетуде';
  }

  @override
  String get maintenanceBlockingDescription =>
      'Сақталмаған өзгерістер жоғалмайды. Сәлден кейін қайталап көріңіз.';

  @override
  String get appealComingSoon => 'Шағымдану жақын арада қолжетімді болады';

  @override
  String pendingActionTitle(String action) {
    return 'Жалғастыру: $action?';
  }

  @override
  String get pendingActionConfirm => 'Жалғастыру';

  @override
  String get pendingActionCancel => 'Бас тарту';

  @override
  String get pendingActionFailed =>
      'Әрекетті орындау мүмкін болмады. Қайталап көріңіз.';

  @override
  String get otherProfileWallTitle => 'Профильді ашу үшін тіркеліңіз';

  @override
  String get otherProfileWallDescription =>
      'Адамдардың профильдерін тек Kezin қатысушылары көреді. Тіркелу бірнеше минутты алады.';

  @override
  String get otherProfileWallBenefitProfiles =>
      'Ұйымдастырушылардың профильдері мен статистикасы';

  @override
  String get otherProfileWallBenefitJoin =>
      'Кездесулерге жазылу және күту тізімі';

  @override
  String get otherProfileWallBenefitChats => 'Кездесу чаттары мен еске салулар';

  @override
  String get requestWallTitle => 'Сұранысты ашу үшін тіркеліңіз';

  @override
  String get requestWallDescription =>
      'Сұраныстарыңыз кіргеннен кейін тек өзіңізге көрінеді. Тіркелу бірнеше минутты алады.';

  @override
  String get requestActionDownload => 'Жүктеу';

  @override
  String get pendingActionCreateEvent => 'кездесу құру';

  @override
  String get requestActionCancelRequest => 'Сұранысты болдырмау';

  @override
  String get pendingActionOpenChat => 'чатты ашу';
}
