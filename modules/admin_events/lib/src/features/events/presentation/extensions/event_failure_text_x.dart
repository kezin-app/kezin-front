import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_events/gen/l10n/admin_events_localizations.dart';
import 'package:core/core.dart';
import 'package:shared/admin_navigation.dart';

/// What the server's stable error codes of the event operations say to
/// staff (never the message text of the server).
extension EventFailureTextX on Failure {
  String? get eventErrorCode {
    final failure = this;
    return failure is AdminApiFailure ? failure.errorCode : null;
  }

  bool get isEventNotFound => eventErrorCode == 'EVENT_NOT_FOUND';

  /// A cancelled event, or one that has no attendance (BRQ-13 A20).
  bool get isAttendanceUnavailable =>
      eventErrorCode == 'ATTENDANCE_NOT_AVAILABLE';

  String eventMessage(AdminEventsLocalizations l10n) {
    if (isForbidden) return l10n.eventsErrorForbidden;
    if (this is NoConnectionFailure) return l10n.eventsOfflineTitle;
    return switch (eventErrorCode) {
      'EVENT_NOT_FOUND' => l10n.eventNotFoundTitle,
      'ATTENDANCE_NOT_AVAILABLE' => l10n.attendanceUnavailableTitle,
      'INVALID_SORT_KEY' || 'VALIDATION_ERROR' => l10n.eventsErrorInvalid,
      _ => l10n.eventsError,
    };
  }
}
