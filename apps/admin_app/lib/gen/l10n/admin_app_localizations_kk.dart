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
  String get dashboard => 'Басты бет';

  @override
  String get users => 'Пайдаланушылар';

  @override
  String get logout => 'Шығу';

  @override
  String get logoutTitle => 'Шығу керек пе?';

  @override
  String get logoutMessage =>
      'Әкімші панеліне кіру үшін қайта авторизациядан өту қажет.';

  @override
  String get cancel => 'Бас тарту';

  @override
  String get devTalkerOpen => 'Talker ашу';

  @override
  String get devTalkerDockLeft => 'Talker басқаруын оңға жылжыту';

  @override
  String get devTalkerDockRight => 'Talker басқаруын солға жылжыту';

  @override
  String get adminAccessRequired => 'Тек әкімшілер кіре алады.';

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
}
