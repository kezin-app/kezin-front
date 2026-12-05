import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';

/// The last list read for one user, kept on the device so the center shows
/// something offline (BRQ-10 A9). Keyed by the user so an account switch
/// never shows another person's items.
abstract interface class NotificationCache {
  Future<List<AppNotification>?> read(String userId);

  Future<void> write(String userId, List<AppNotification> items);

  Future<void> clear(String userId);
}
