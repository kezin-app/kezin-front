import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert.dart';
import 'package:core/core.dart';

abstract interface class StaffAlertRepository {
  /// `admin_notifications_list_staff_alerts`, newest first; [unreadOnly]
  /// narrows it to what the badge counts. A [background] request is one the
  /// staff member did not make: it does not keep the session from ending by
  /// idleness (BRQ-13 A16).
  FutureEither<StaffAlertPage> list({
    required int page,
    int limit = StaffAlertRules.pageSize,
    bool unreadOnly = false,
    bool background = false,
  });

  /// `admin_notifications_mark_staff_alert_read`.
  FutureEither<StaffAlert> markRead(String alertId);
}
