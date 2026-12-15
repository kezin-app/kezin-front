import 'package:client_attendance/src/common/domain/failures/attendance_failure.dart';
import 'package:core/core.dart';

/// Maps the backend refusals of the attendance actions to
/// [AttendanceFailure] by `details.error_code`. Any other code, and every
/// transport failure, stays as it is.
extension AttendanceFailureMapper on Failure {
  Failure toAttendanceFailure() {
    final failure = this;
    final details = failure.details;
    if (failure is! BackendFailure || details == null) return failure;
    final reason = switch (details.errorCode) {
      'EVENT_NOT_FOUND' => AttendanceFailureReason.eventUnavailable,
      'NOT_EVENT_ORGANIZER' => AttendanceFailureReason.notOrganizer,
      'ATTENDANCE_NOT_AVAILABLE' => AttendanceFailureReason.notAvailable,
      'CHECK_OFF_NOT_OPEN' => AttendanceFailureReason.checkOffNotOpen,
      'CHECK_OFF_WINDOW_CLOSED' => AttendanceFailureReason.checkOffWindowClosed,
      'ATTENDANCE_USER_NOT_PARTICIPANT' =>
        AttendanceFailureReason.notParticipant,
      'ATTENDANCE_AUTHOR_RECORD_LOCKED' =>
        AttendanceFailureReason.authorRecordLocked,
      'ATTENDANCE_QR_REMOVAL_CONFIRMATION_REQUIRED' =>
        AttendanceFailureReason.qrRemovalConfirmationRequired,
      'QR_CODE_INVALID' => AttendanceFailureReason.qrInvalid,
      'QR_CODE_OTHER_EVENT' => AttendanceFailureReason.qrOtherEvent,
      'QR_CODE_NOT_YET_VALID' => AttendanceFailureReason.qrNotYetValid,
      'QR_CODE_EXPIRED' => AttendanceFailureReason.qrExpired,
      'ORGANIZER_CANNOT_SCAN' => AttendanceFailureReason.organizerCannotScan,
      'SCAN_JOIN_EVENT_STARTED' => AttendanceFailureReason.scanJoinEventStarted,
      'SCAN_JOIN_APPROVAL_ONLY' => AttendanceFailureReason.scanJoinApprovalOnly,
      'EVENT_RESTRICTION_NOT_MET' => AttendanceFailureReason.restrictionNotMet,
      'PRIVATE_EVENT_JOIN_RIGHT_REQUIRED' =>
        AttendanceFailureReason.invitationRequired,
      'GENDER_NOT_DECLARED' => AttendanceFailureReason.genderNotDeclared,
      'EVENT_FULL' => AttendanceFailureReason.eventFull,
      'PHONE_VERIFICATION_REQUIRED' ||
      'RISK_ACKNOWLEDGMENT_REQUIRED' => AttendanceFailureReason.gateRequired,
      'IDEMPOTENCY_KEY_IN_PROGRESS' => AttendanceFailureReason.inProgress,
      _ => null,
    };
    if (reason == null) return failure;
    return AttendanceFailure(
      reason: reason,
      source: failure.source,
      details: details,
    );
  }
}
