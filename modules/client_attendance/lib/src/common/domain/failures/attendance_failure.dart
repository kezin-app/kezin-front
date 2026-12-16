import 'package:core/core.dart';

/// Why the server refused an attendance action (BRQ-06 error codes).
enum AttendanceFailureReason {
  /// `EVENT_NOT_FOUND`.
  eventUnavailable,

  /// `NOT_EVENT_ORGANIZER`: the screen is for the Organizer only.
  notOrganizer,

  /// `ATTENDANCE_NOT_AVAILABLE`: for example a cancelled event (A9).
  notAvailable,

  /// `CHECK_OFF_NOT_OPEN`: before the start.
  checkOffNotOpen,

  /// `CHECK_OFF_WINDOW_CLOSED`: after end + 24 h (A7, AC6).
  checkOffWindowClosed,

  /// `ATTENDANCE_USER_NOT_PARTICIPANT`: a waitlisted or unknown user (AC7).
  notParticipant,

  /// `ATTENDANCE_AUTHOR_RECORD_LOCKED`: the Organizer's own row (R11).
  authorRecordLocked,

  /// `ATTENDANCE_QR_REMOVAL_CONFIRMATION_REQUIRED` (S3 step 1, AC13).
  qrRemovalConfirmationRequired,

  /// `QR_CODE_INVALID`: not a code of this app.
  qrInvalid,

  /// `QR_CODE_OTHER_EVENT` (A6).
  qrOtherEvent,

  /// `QR_CODE_NOT_YET_VALID` (A1).
  qrNotYetValid,

  /// `QR_CODE_EXPIRED` (A1, AC2).
  qrExpired,

  /// `ORGANIZER_CANNOT_SCAN`: the Organizer is recorded automatically.
  organizerCannotScan,

  /// `SCAN_JOIN_EVENT_STARTED` (A2).
  scanJoinEventStarted,

  /// `SCAN_JOIN_APPROVAL_ONLY`: an Approval event or a restricted user (A2).
  scanJoinApprovalOnly,

  /// `EVENT_RESTRICTION_NOT_MET`; a block is never revealed (BRQ-05 A4).
  restrictionNotMet,

  /// `PRIVATE_EVENT_JOIN_RIGHT_REQUIRED`: a Private Event the scanning user
  /// has no invitation to (BRQ-05 A13).
  invitationRequired,

  /// `GENDER_NOT_DECLARED`.
  genderNotDeclared,

  /// `EVENT_FULL` (A2): no waitlist is offered from the scanner.
  eventFull,

  /// `PHONE_VERIFICATION_REQUIRED` or `RISK_ACKNOWLEDGMENT_REQUIRED`: the
  /// server's second guard behind the client gate.
  gateRequired,

  /// `IDEMPOTENCY_KEY_IN_PROGRESS`: the first try of a resent scan still runs.
  inProgress,
}

/// A refusal of an attendance action, typed by `details.error_code` (never by
/// message text).
final class AttendanceFailure extends Failure {
  const AttendanceFailure({
    required this.reason,
    required super.source,
    super.details,
  });

  final AttendanceFailureReason reason;

  @override
  List<Object?> get props => [...super.props, reason];
}
