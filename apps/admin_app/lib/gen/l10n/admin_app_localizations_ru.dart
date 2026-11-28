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
  String get logout => 'Выйти';

  @override
  String get logoutTitle => 'Выйти?';

  @override
  String get logoutMessage =>
      'Чтобы продолжить работу в админке, потребуется войти снова.';

  @override
  String get cancel => 'Отмена';

  @override
  String get devTalkerOpen => 'Открыть Talker';

  @override
  String get devTalkerDockLeft => 'Переместить Talker вправо';

  @override
  String get devTalkerDockRight => 'Переместить Talker влево';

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

  @override
  String get sectionModeration => 'Модерация';

  @override
  String get sectionUsers => 'Пользователи';

  @override
  String get sectionEvents => 'Встречи';

  @override
  String get sectionPlaces => 'Места';

  @override
  String get sectionMetrics => 'Метрики';

  @override
  String get sectionCompliance => 'Соответствие требованиям';

  @override
  String get sectionIncidents => 'Инциденты';

  @override
  String get roleSuperAdmin => 'Суперадминистратор';

  @override
  String get roleAdmin => 'Администратор';

  @override
  String get roleModerator => 'Модератор';

  @override
  String get roleSupport => 'Поддержка';

  @override
  String get homeEmptyTitle => 'Добро пожаловать в Kezin Админ';

  @override
  String get homeEmptyDescription => 'Выберите раздел в боковом меню.';

  @override
  String sectionComingSoonTitle(String section) {
    return 'Раздел «$section» скоро появится';
  }

  @override
  String get sectionComingSoonDescription =>
      'В этой версии раздел пока недоступен.';

  @override
  String get pageNotFoundTitle => 'Страница не найдена';

  @override
  String get pageNotFoundDescription => 'Выберите раздел в боковом меню.';

  @override
  String sidebarBadgeLabel(int count) {
    return 'Новых: $count';
  }

  @override
  String get accountMenuSemanticLabel => 'Меню аккаунта';
}
