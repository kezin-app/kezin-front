// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_users_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AdminUsersLocalizationsKk extends AdminUsersLocalizations {
  AdminUsersLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get usersTitle => 'Пайдаланушылар';

  @override
  String get usersRefresh => 'Жаңарту';

  @override
  String get usersSearchHint =>
      'Телефон, атау, пайдаланушы ID немесе іс-шара ID';

  @override
  String get usersSearch => 'Іздеу';

  @override
  String get usersSearchHelp =>
      'Телефон бойынша іздеу қолжетімділік журналында жасырылған нөмірмен жазылады.';

  @override
  String get usersSearchByLabel => 'Іздеу тәсілі';

  @override
  String get usersSearchByAuto => 'Автоматты';

  @override
  String get usersSearchByPhone => 'Телефон';

  @override
  String get usersSearchByDisplayName => 'Атауы';

  @override
  String get usersSearchByUserId => 'Пайдаланушы ID';

  @override
  String get usersSearchByEventId => 'Іс-шара ID';

  @override
  String get usersFilters => 'Сүзгілер';

  @override
  String usersFiltersWithCount(int count) {
    return 'Сүзгілер ($count)';
  }

  @override
  String get usersFiltersSubtitle => 'Пайдаланушылар тізімін тарылту';

  @override
  String get usersFiltersReset => 'Тазарту';

  @override
  String get usersFiltersApply => 'Қолдану';

  @override
  String get usersFilterStatus => 'Пайдаланушы мәртебесі';

  @override
  String get usersFilterStatusAll => 'Барлық мәртебе';

  @override
  String get usersFilterStatusActive => 'Белсенді';

  @override
  String get usersFilterStatusBlocked => 'Бұғатталған';

  @override
  String get usersColumnName => 'Атауы';

  @override
  String get usersColumnPhone => 'Телефон';

  @override
  String get usersColumnStatus => 'Мәртебе';

  @override
  String get usersColumnRegistered => 'Тіркелген уақыты';

  @override
  String get usersErasedName => 'Жойылған аккаунт';

  @override
  String get usersNoPhone => 'Телефон жоқ';

  @override
  String usersPhoneMasked(String last4) {
    return '•••• $last4';
  }

  @override
  String get usersStatusActive => 'Белсенді';

  @override
  String get usersStatusSuspended => 'Тоқтатылған';

  @override
  String get usersStatusBanned => 'Бұғатталған';

  @override
  String get usersStatusDeletionRequested => 'Жою сұралған';

  @override
  String get usersStatusDeleted => 'Жойылған';

  @override
  String get usersEmptyTitle => 'Пайдаланушы табылмады';

  @override
  String get usersEmptyDescription => 'Әзірге аккаунттар жоқ.';

  @override
  String get usersEmptyFilteredDescription =>
      'Бұл іздеу немесе сүзгі бойынша ештеңе табылмады. Мәтін мен іздеу түрін қараңыз.';

  @override
  String get usersErrorTitle => 'Пайдаланушыларды жүктеу мүмкін болмады';

  @override
  String get usersErrorDescription => 'Біраздан кейін қайталап көріңіз.';

  @override
  String get usersOfflineTitle => 'Байланыс жоқ';

  @override
  String get usersOfflineDescription => 'Байланысты тексеріп, қайта көріңіз.';

  @override
  String get usersSearchRefusedTitle => 'Бұл іздеуді орындау мүмкін емес';

  @override
  String get usersErrorSearchInvalid =>
      'Мәтін іздеу түріне сәйкес келмейді: телефон ел кодымен жазылады (+7…), ID — UUID, мәтін ұзындығы 100 таңбаға дейін.';

  @override
  String get usersRetry => 'Қайталау';

  @override
  String get usersOpenUnavailable => 'Профиль әзірге қолжетімсіз.';

  @override
  String usersPagination(int page, int total) {
    return '$page / $total бет';
  }
}
