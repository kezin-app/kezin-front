// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AdminAppLocalizationsRu extends AdminAppLocalizations {
  AdminAppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String adminAppTitle(String appName) {
    return '$appName Админ';
  }

  @override
  String get logout => 'Выйти';

  @override
  String get logoutTitle => 'Выйти?';

  @override
  String get logoutMessage =>
      'Чтобы продолжить работу в админке, потребуется войти снова.';

  @override
  String get unsavedDiscardTitle => 'Отменить несохранённые изменения?';

  @override
  String get unsavedDiscardMessage =>
      'Введённые данные не сохранены и будут потеряны.';

  @override
  String get unsavedDiscard => 'Отменить изменения';

  @override
  String get unsavedKeepEditing => 'Продолжить редактирование';

  @override
  String get unsavedSwitchTitle => 'Уйти, не сохранив изменения?';

  @override
  String get unsavedSwitchMessage =>
      'Введённые данные не сохранены. Они останутся в своём разделе, пока приложение открыто; при перезагрузке страницы или выходе они будут потеряны.';

  @override
  String get unsavedSwitch => 'Перейти в другой раздел';

  @override
  String get logoutUnsavedMessage =>
      'Есть несохранённые изменения, при выходе они будут потеряны.';

  @override
  String get cancel => 'Отмена';

  @override
  String get sessionLoadFailureTitle =>
      'Не удалось загрузить сессию администратора';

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
    return 'Панель администратора работает в окне шириной от $minWidth px. Откройте её на компьютере или расширьте окно браузера.';
  }

  @override
  String get desktopGateSemanticsLabel =>
      'Панель администратора доступна только в браузере на компьютере';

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
  String get sectionCompliance => 'Комплаенс';

  @override
  String get roleSuperAdmin => 'Суперадминистратор';

  @override
  String get roleAdmin => 'Администратор';

  @override
  String get roleModerator => 'Модератор';

  @override
  String get roleSupport => 'Поддержка';

  @override
  String get homeEmptyTitle => 'Добро пожаловать в панель администратора';

  @override
  String get homeEmptyDescription => 'Выберите раздел в боковом меню.';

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
