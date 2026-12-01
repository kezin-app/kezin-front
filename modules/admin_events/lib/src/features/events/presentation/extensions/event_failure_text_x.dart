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

  /// The tab changed under the moderator (a record was added or removed, the
  /// window or the participant changed): the dialog closes and the tab
  /// reloads.
  bool get isAttendanceStale => switch (eventErrorCode) {
    'ATTENDANCE_RECORD_ALREADY_EXISTS' ||
    'ATTENDANCE_RECORD_NOT_FOUND' ||
    'ATTENDANCE_CORRECTION_WINDOW_OPEN' ||
    'ATTENDANCE_USER_NOT_PARTICIPANT' ||
    'ATTENDANCE_NOT_AVAILABLE' ||
    'EVENT_NOT_FOUND' => true,
    _ => false,
  };

  /// The reason is the field's own error, not the dialog's banner.
  bool get isAttendanceReasonError =>
      eventErrorCode == 'ATTENDANCE_CORRECTION_REASON_REQUIRED' ||
      eventErrorCode == 'VALIDATION_ERROR';

  /// What a failed correction says (BRQ-13 A19-A22, BRQ-06 R3).
  String attendanceCorrectionMessage(AdminEventsLocalizations l10n) {
    if (isForbidden) return l10n.eventsErrorForbidden;
    if (this is NoConnectionFailure) return l10n.eventsOfflineTitle;
    return switch (eventErrorCode) {
      'ATTENDANCE_CORRECTION_REASON_REQUIRED' ||
      'VALIDATION_ERROR' => l10n.attendanceCorrectionReasonError,
      'ATTENDANCE_USER_NOT_PARTICIPANT' => l10n.attendanceErrorNotParticipant,
      'ATTENDANCE_AUTHOR_RECORD_LOCKED' => l10n.attendanceErrorAuthorLocked,
      'ATTENDANCE_RECORD_ALREADY_EXISTS' => l10n.attendanceErrorAlreadyExists,
      'ATTENDANCE_RECORD_NOT_FOUND' => l10n.attendanceErrorRecordNotFound,
      'ATTENDANCE_CORRECTION_WINDOW_OPEN' => l10n.attendanceErrorWindowOpen,
      'ADMIN_CASE_LINK_INVALID' => l10n.attendanceErrorCaseLinkInvalid,
      'ATTENDANCE_NOT_AVAILABLE' => l10n.attendanceUnavailableTitle,
      'EVENT_NOT_FOUND' => l10n.eventNotFoundTitle,
      _ => l10n.attendanceCorrectionError,
    };
  }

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
