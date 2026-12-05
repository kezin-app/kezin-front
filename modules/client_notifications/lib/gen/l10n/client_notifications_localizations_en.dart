// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_notifications_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientNotificationsLocalizationsEn
    extends ClientNotificationsLocalizations {
  ClientNotificationsLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsEarlier => 'Earlier';

  @override
  String get notificationsEmptyTitle => 'Nothing new yet';

  @override
  String get notificationsEmptyDescription =>
      'Changes to your events and requests will show up here.';

  @override
  String get notificationsOfflineBanner =>
      'No connection. Showing the last saved list.';

  @override
  String get notificationsLoadFailedTitle => 'Could not load notifications';

  @override
  String get notificationsLoadFailedDescription =>
      'Check your connection and try again.';

  @override
  String get notificationsRetry => 'Try again';
}
