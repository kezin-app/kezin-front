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

  @override
  String get passwordSetupTitle => 'Құпиясөз орнатыңыз';

  @override
  String get passwordSetupDescription =>
      'Әкімші панеліне электрондық пошта мен осы құпиясөз арқылы кіресіз.';

  @override
  String get passwordSetupPasswordLabel => 'Жаңа құпиясөз';

  @override
  String get passwordSetupPasswordHelper => 'Кемінде 12 таңба.';

  @override
  String get passwordSetupConfirmationLabel => 'Құпиясөзді қайталаңыз';

  @override
  String get passwordSetupSubmit => 'Құпиясөз орнату';

  @override
  String get passwordSetupErrorTooShort => 'Кемінде 12 таңба пайдаланыңыз.';

  @override
  String get passwordSetupErrorTooLong =>
      'Құпиясөз тым ұзын. Азырақ таңба пайдаланыңыз.';

  @override
  String get passwordSetupErrorMismatch => 'Құпиясөздер сәйкес келмейді.';

  @override
  String get passwordSetupErrorTooWeak =>
      'Бұл құпиясөзді табу оңай. Басқасын таңдаңыз.';

  @override
  String get passwordSetupErrorGeneric =>
      'Құпиясөзді орнату мүмкін болмады. Қайталап көріңіз.';

  @override
  String get passwordSetupLinkInvalidTitle => 'Сілтеме енді жарамсыз';

  @override
  String get passwordSetupLinkInvalidDescription =>
      'Құпиясөз орнату сілтемесі пайдаланылған немесе 72 сағаттан ескі. Әкімшіден жаңа сілтеме сұраңыз.';

  @override
  String get passwordSetupGoToSignIn => 'Кіруге өту';

  @override
  String get passwordSetupSuccess =>
      'Құпиясөз орнатылды. Электрондық пошта мен жаңа құпиясөз арқылы кіріңіз.';

  @override
  String get authSessionEndedIdle =>
      '30 минут әрекетсіздіктен кейін жүйеден шықтыңыз.';

  @override
  String get authSessionEndedRevoked => 'Сеансыңыз аяқталды. Қайта кіріңіз.';
}
