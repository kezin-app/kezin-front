// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AdminAppLocalizationsKk extends AdminAppLocalizations {
  AdminAppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String adminAppTitle(String appName) {
    return '$appName Әкімші';
  }

  @override
  String get logout => 'Шығу';

  @override
  String get logoutTitle => 'Шығасыз ба?';

  @override
  String get logoutMessage =>
      'Әкімші панелін қолдануды жалғастыру үшін қайта кіру керек.';

  @override
  String get unsavedDiscardTitle =>
      'Сақталмаған өзгерістерден бас тартасыз ба?';

  @override
  String get unsavedDiscardMessage =>
      'Енгізілген деректер сақталмаған және жоғалады.';

  @override
  String get unsavedDiscard => 'Өзгерістерден бас тарту';

  @override
  String get unsavedKeepEditing => 'Өңдеуді жалғастыру';

  @override
  String get unsavedSwitchTitle => 'Өзгерістерді сақтамай кетесіз бе?';

  @override
  String get unsavedSwitchMessage =>
      'Енгізілген деректер сақталмаған. Қолданба ашық тұрғанда олар өз бөлімінде қалады; бетті қайта жүктегенде немесе шыққанда жоғалады.';

  @override
  String get unsavedSwitch => 'Басқа бөлімге өту';

  @override
  String get logoutUnsavedMessage =>
      'Сақталмаған өзгерістер бар, шыққанда олар жоғалады.';

  @override
  String get cancel => 'Бас тарту';

  @override
  String get sessionLoadFailureTitle =>
      'Әкімші сессиясын жүктеу мүмкін болмады';

  @override
  String get retry => 'Қайталау';

  @override
  String get account => 'Аккаунт';

  @override
  String get adminNavigation => 'Әкімші бөлімдері';

  @override
  String get desktopGateTitle => 'Компьютердегі браузерде ашыңыз';

  @override
  String desktopGateDescription(int minWidth) {
    return 'Әкімші панелі ені кемінде $minWidth px терезеде жұмыс істейді. Оны компьютерде ашыңыз немесе браузер терезесін кеңейтіңіз.';
  }

  @override
  String get desktopGateSemanticsLabel =>
      'Әкімші панелі тек компьютердегі браузерде қолжетімді';

  @override
  String get sectionModeration => 'Модерация';

  @override
  String get sectionUsers => 'Пайдаланушылар';

  @override
  String get sectionEvents => 'Кездесулер';

  @override
  String get sectionPlaces => 'Орындар';

  @override
  String get sectionMetrics => 'Метрикалар';

  @override
  String get sectionCompliance => 'Талаптарға сәйкестік';

  @override
  String get roleSuperAdmin => 'Суперәкімші';

  @override
  String get roleAdmin => 'Әкімші';

  @override
  String get roleModerator => 'Модератор';

  @override
  String get roleSupport => 'Қолдау';

  @override
  String get homeEmptyTitle => 'Әкімші панеліне қош келдіңіз';

  @override
  String get homeEmptyDescription => 'Бүйірлік мәзірден бөлімді таңдаңыз.';

  @override
  String get pageNotFoundTitle => 'Бет табылмады';

  @override
  String get pageNotFoundDescription => 'Бүйірлік мәзірден бөлімді таңдаңыз.';

  @override
  String sidebarBadgeLabel(int count) {
    return 'Жаңа: $count';
  }

  @override
  String get accountMenuSemanticLabel => 'Тіркелгі мәзірі';
}
