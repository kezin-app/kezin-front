// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_plans_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientPlansLocalizationsKk extends ClientPlansLocalizations {
  ClientPlansLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get planDraftUntitled => 'Атауы жоқ кездесу';

  @override
  String get planNoDate => 'Күні көрсетілмеген';

  @override
  String planDateTime(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$dateString · $timeString';
  }

  @override
  String planDay(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.d(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String planMonth(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMM(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String planWeekday(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.E(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get planStatusGoing => 'Сіз барасыз';

  @override
  String get planStatusPending => 'Өтінім жіберілді';

  @override
  String get planStatusWaitlisted => 'Күту тізімінде';

  @override
  String planStatusWaitlistedPosition(int position) {
    return 'Күту тізімі: $position-орын';
  }

  @override
  String get planStatusOrganizing => 'Сіз ұйымдастырушысыз';

  @override
  String get planStatusDraft => 'Нобай';

  @override
  String get planStatusUnderReview => 'Қаралуда';

  @override
  String get planStatusCancelled => 'Бас тартылды';

  @override
  String planStatusCancelledWithReason(String reason) {
    return 'Бас тартылды: $reason';
  }

  @override
  String get planActionConfirm => 'Мен барамын';

  @override
  String get planActionShowQr => 'QR көрсету';

  @override
  String get planActionScanQr => 'QR сканерлеу';

  @override
  String get planUpcomingEmptyTitle => 'Алдағы кездесулер жоқ';

  @override
  String get planUpcomingEmptyDescription =>
      'Мұнда сіз барайын деген немесе ұйымдастыратын кездесулер көрінеді.';

  @override
  String get planFindEvent => 'Кездесу табу';

  @override
  String get planCreateEvent => 'Кездесу жасау';

  @override
  String get planLoadErrorTitle => 'Кездесулерді жүктеу мүмкін болмады';

  @override
  String get planLoadErrorDescription => 'Біраздан кейін қайталап көріңіз.';

  @override
  String get planOfflineDescription => 'Байланысты тексеріп, қайталап көріңіз.';

  @override
  String get planOfflineBanner =>
      'Байланыс жоқ. Соңғы рет көрген тізім көрсетілген.';

  @override
  String get planRetry => 'Қайталау';

  @override
  String get planTabUpcoming => 'Алдағы';

  @override
  String get planTabPast => 'Өткен';

  @override
  String get planTabsLabel => 'Менің кездесулерімнің тізімдері';

  @override
  String get planStatusAttended => 'Сіз болдыңыз';

  @override
  String get planStatusMissed => 'Өткізіп алдыңыз';

  @override
  String get planStatusUnrecorded => 'Қатысу әлі белгіленбеген';

  @override
  String get planStatusAuthor => 'Сіз кездесу авторысыз';

  @override
  String get planStatusAuthorRecorded =>
      'Сіз кездесу авторысыз · Қатысу белгіленді';

  @override
  String get planStatusAuthorNotRecorded =>
      'Сіз кездесу авторысыз · Қатысу белгіленбеді';

  @override
  String get planActionCheckOff => 'Кім болғанын белгілеу';

  @override
  String get planPastEmptyTitle => 'Өткен кездесулер әзірге жоқ';

  @override
  String get planPastEmptyDescription =>
      'Мұнда сіз болған немесе ұйымдастырған кездесулер сақталады.';

  @override
  String get planTabSaved => 'Сақталғандар';

  @override
  String get planSavedEnded => 'Аяқталды';

  @override
  String get planSavedHidden => 'Қолжетімсіз';

  @override
  String get planSavedFull => 'Орын жоқ';

  @override
  String planSavedSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count орын қалды',
    );
    return '$_temp0';
  }

  @override
  String get planSavedRemoved => 'Сақталғандардан өшірілді';

  @override
  String get planSavedUndo => 'Болдырмау';

  @override
  String get planSavedUpdateFailed =>
      'Сақталғандарды жаңарту мүмкін болмады. Қайталап көріңіз.';

  @override
  String get planSavedEmptyTitle => 'Әзірге ештеңе сақталмаған';

  @override
  String get planSavedEmptyDescription =>
      'Кездесуді кейінге сақтау үшін оның карточкасындағы бетбелгіні басыңыз.';

  @override
  String get planChatEntry => 'Чат';

  @override
  String planChatEntryUnread(String count) {
    return 'Чат · $count';
  }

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
}
