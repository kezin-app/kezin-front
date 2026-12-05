// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_notifications_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientNotificationsLocalizationsKk
    extends ClientNotificationsLocalizations {
  ClientNotificationsLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get notificationsTitle => 'Хабарландырулар';

  @override
  String get notificationsMarkAllRead => 'Барлығын оқылды деп белгілеу';

  @override
  String get notificationsToday => 'Бүгін';

  @override
  String get notificationsEarlier => 'Бұрын';

  @override
  String get notificationsEmptyTitle => 'Әзірге жаңалық жоқ';

  @override
  String get notificationsEmptyDescription =>
      'Кездесулеріңіз бен сұрауларыңыздағы өзгерістер осында көрсетіледі.';

  @override
  String get notificationsOfflineBanner =>
      'Байланыс жоқ. Соңғы сақталған тізім көрсетілді.';

  @override
  String get notificationsLoadFailedTitle =>
      'Хабарландыруларды жүктеу мүмкін болмады';

  @override
  String get notificationsLoadFailedDescription =>
      'Байланысты тексеріп, қайталап көріңіз.';

  @override
  String get notificationsRetry => 'Қайталау';

  @override
  String get pushExplainTitle => 'Хабарландыруларды қосыңыз';

  @override
  String get pushExplainMessage =>
      'Өтінімдеріңіз бен кездесулердегі өзгерістер туралы хабарлаймыз және басталар алдында еске саламыз.';

  @override
  String get pushExplainEnable => 'Қосу';

  @override
  String get pushExplainLater => 'Қазір емес';

  @override
  String get pushDeniedTitle => 'Хабарландырулар өшірулі';

  @override
  String get pushDeniedMessage =>
      'Барлығы бұрынғыша осында болады. Телефонға хабарландыру алу үшін оларды жүйе параметрлерінен қосыңыз.';

  @override
  String get pushDeniedOpenSettings => 'Параметрлерді ашу';
}
