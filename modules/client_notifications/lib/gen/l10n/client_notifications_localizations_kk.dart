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
}
