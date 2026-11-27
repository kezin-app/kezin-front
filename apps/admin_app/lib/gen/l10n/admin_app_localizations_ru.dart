// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AdminAppLocalizationsRu extends AdminAppLocalizations {
  AdminAppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get adminAppTitle => 'Kezin Админ';

  @override
  String get dashboard => 'Главная';

  @override
  String get users => 'Пользователи';

  @override
  String get logout => 'Выйти';

  @override
  String get logoutTitle => 'Выйти?';

  @override
  String get logoutMessage =>
      'Для доступа к панели администратора потребуется войти снова.';

  @override
  String get cancel => 'Отмена';

  @override
  String get devTalkerOpen => 'Открыть Talker';

  @override
  String get devTalkerDockLeft => 'Переместить Talker вправо';

  @override
  String get devTalkerDockRight => 'Переместить Talker влево';

  @override
  String get adminAccessRequired => 'Войти могут только администраторы.';

  @override
  String get sessionLoadFailureTitle =>
      'Не удалось загрузить сессию администратора';

  @override
  String get sessionLoadFailureMessage =>
      'Проверьте подключение и повторите попытку.';

  @override
  String get retry => 'Повторить';

  @override
  String get account => 'Аккаунт';

  @override
  String get adminNavigation => 'Разделы админки';

  @override
  String get desktopGateTitle => 'Откройте в браузере на компьютере';

  @override
  String desktopGateDescription(int minWidth) {
    return 'Kezin Админ работает в окне шириной от $minWidth px. Откройте его на компьютере или расширьте окно браузера.';
  }

  @override
  String get desktopGateSemanticsLabel =>
      'Kezin Админ доступен только в браузере на компьютере';
}
