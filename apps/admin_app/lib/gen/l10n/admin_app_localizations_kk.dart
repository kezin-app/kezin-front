// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AdminAppLocalizationsKk extends AdminAppLocalizations {
  AdminAppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get adminAppTitle => 'Kezin Әкімші';

  @override
  String get logout => 'Шығу';

  @override
  String get logoutTitle => 'Шығасыз ба?';

  @override
  String get logoutMessage =>
      'Әкімші панелін қолдануды жалғастыру үшін қайта кіру керек.';

  @override
  String get cancel => 'Бас тарту';

  @override
  String get devTalkerOpen => 'Talker ашу';

  @override
  String get devTalkerDockLeft => 'Talker басқаруын оңға жылжыту';

  @override
  String get devTalkerDockRight => 'Talker басқаруын солға жылжыту';

  @override
  String get sessionLoadFailureTitle =>
      'Әкімші сессиясын жүктеу мүмкін болмады';

  @override
  String get sessionLoadFailureMessage =>
      'Қосылымды тексеріп, әрекетті қайталаңыз.';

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
    return 'Kezin Әкімші ені кемінде $minWidth px терезеде жұмыс істейді. Оны компьютерде ашыңыз немесе браузер терезесін кеңейтіңіз.';
  }

  @override
  String get desktopGateSemanticsLabel =>
      'Kezin Әкімші тек компьютердегі браузерде қолжетімді';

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
  String get sectionIncidents => 'Инциденттер';

  @override
  String get roleSuperAdmin => 'Суперәкімші';

  @override
  String get roleAdmin => 'Әкімші';

  @override
  String get roleModerator => 'Модератор';

  @override
  String get roleSupport => 'Қолдау';

  @override
  String get homeEmptyTitle => 'Kezin Әкімшісіне қош келдіңіз';

  @override
  String get homeEmptyDescription => 'Бүйірлік мәзірден бөлімді таңдаңыз.';

  @override
  String sectionComingSoonTitle(String section) {
    return '«$section» бөлімі жақында қосылады';
  }

  @override
  String get sectionComingSoonDescription =>
      'Бұл нұсқада бөлім әзірге қолжетімсіз.';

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
