import 'package:client_attendance/src/common/domain/failures/attendance_failure.dart';
import 'package:client_attendance/src/common/presentation/extensions/client_attendance_context_x.dart';
import 'package:flutter/widgets.dart';

/// What the scanner tells the user about a refused scan (BRQ-06 A1, A2, A6,
/// BRQ-05 A13): a title and a description, never the server's text.
extension AttendanceFailureTextX on AttendanceFailure {
  String scanTitle(BuildContext context) {
    final l10n = context.l10n;
    return switch (reason) {
      AttendanceFailureReason.qrOtherEvent => l10n.scannerOtherEventTitle,
      AttendanceFailureReason.qrNotYetValid => l10n.scannerNotYetValidTitle,
      AttendanceFailureReason.qrExpired => l10n.scannerExpiredTitle,
      AttendanceFailureReason.qrInvalid => l10n.scannerInvalidTitle,
      AttendanceFailureReason.organizerCannotScan => l10n.scannerOrganizerTitle,
      AttendanceFailureReason.scanJoinEventStarted ||
      AttendanceFailureReason.scanJoinApprovalOnly ||
      AttendanceFailureReason.restrictionNotMet ||
      AttendanceFailureReason.invitationRequired ||
      AttendanceFailureReason.eventFull ||
      AttendanceFailureReason.genderNotDeclared => l10n.scannerNotJoinableTitle,
      _ => l10n.scannerUnavailableTitle,
    };
  }

  String scanDescription(BuildContext context) {
    final l10n = context.l10n;
    return switch (reason) {
      AttendanceFailureReason.qrOtherEvent => l10n.scannerOtherEventDescription,
      AttendanceFailureReason.qrNotYetValid ||
      AttendanceFailureReason.qrExpired => l10n.scannerWindowDescription,
      AttendanceFailureReason.qrInvalid => l10n.scannerInvalidDescription,
      AttendanceFailureReason.organizerCannotScan =>
        l10n.scannerOrganizerDescription,
      AttendanceFailureReason.scanJoinEventStarted =>
        l10n.scannerJoinStartedDescription,
      AttendanceFailureReason.scanJoinApprovalOnly =>
        l10n.scannerJoinApprovalDescription,
      AttendanceFailureReason.restrictionNotMet =>
        l10n.scannerJoinRestrictionDescription,
      AttendanceFailureReason.invitationRequired =>
        l10n.scannerJoinInvitationDescription,
      AttendanceFailureReason.eventFull => l10n.scannerJoinFullDescription,
      AttendanceFailureReason.genderNotDeclared =>
        l10n.scannerJoinGenderDescription,
      _ => l10n.scannerUnavailableDescription,
    };
  }
}
