// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AdminAuthLocalizationsKk extends AdminAuthLocalizations {
  AdminAuthLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get authTitle => 'Кіру';

  @override
  String get authEmailLabel => 'Электрондық пошта';

  @override
  String get authPasswordLabel => 'Құпиясөз';

  @override
  String get authSubmit => 'Кіру';

  @override
  String get authErrorCredentialsInvalid =>
      'Электрондық пошта немесе құпиясөз қате.';

  @override
  String authErrorAccountLocked(String time) {
    return 'Сәтсіз әрекеттер тым көп. Кіру $time дейін бұғатталды.';
  }

  @override
  String get authErrorAccountLockedNoTime =>
      'Сәтсіз әрекеттер тым көп. Кіру уақытша бұғатталды, кейінірек қайталап көріңіз.';

  @override
  String get authErrorAccountDisabled =>
      'Бұл тіркелгі өшірілген. Әкімшіге хабарласыңыз.';

  @override
  String get authErrorAccountSuspended => 'Бұл тіркелгі тоқтатылған.';

  @override
  String get authErrorRateLimited =>
      'Кіру әрекеттері тым көп. Бір минут күтіп, қайталап көріңіз.';

  @override
  String get authErrorGeneric => 'Кіру мүмкін болмады. Қайталап көріңіз.';
}
