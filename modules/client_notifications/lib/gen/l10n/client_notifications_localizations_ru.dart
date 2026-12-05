// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_notifications_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientNotificationsLocalizationsRu
    extends ClientNotificationsLocalizations {
  ClientNotificationsLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get notificationsMarkAllRead => 'Отметить все прочитанными';

  @override
  String get notificationsToday => 'Сегодня';

  @override
  String get notificationsEarlier => 'Ранее';

  @override
  String get notificationsEmptyTitle => 'Пока ничего нового';

  @override
  String get notificationsEmptyDescription =>
      'Здесь появятся изменения по вашим встречам и запросам.';

  @override
  String get notificationsOfflineBanner =>
      'Нет соединения. Показан последний сохранённый список.';

  @override
  String get notificationsLoadFailedTitle => 'Не удалось загрузить уведомления';

  @override
  String get notificationsLoadFailedDescription =>
      'Проверьте соединение и повторите попытку.';

  @override
  String get notificationsRetry => 'Повторить';

  @override
  String get pushExplainTitle => 'Включите уведомления';

  @override
  String get pushExplainMessage =>
      'Сообщим о ваших заявках, изменениях во встречах и напомним перед началом.';

  @override
  String get pushExplainEnable => 'Включить';

  @override
  String get pushExplainLater => 'Не сейчас';

  @override
  String get pushDeniedTitle => 'Уведомления выключены';

  @override
  String get pushDeniedMessage =>
      'Всё по-прежнему будет здесь. Чтобы получать уведомления на телефон, включите их в настройках системы.';

  @override
  String get pushDeniedOpenSettings => 'Открыть настройки';
}
