import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:core/core.dart';
import 'package:shared/admin_navigation.dart';

/// What the server's stable error codes of the case operations say to
/// staff (never the message text of the server).
extension CaseFailureTextX on Failure {
  /// The server's `details.error_code`, if it sent one.
  String? get caseErrorCode {
    final failure = this;
    return failure is AdminApiFailure ? failure.errorCode : null;
  }

  /// Whether the case is not there (`REPORT_CASE_NOT_FOUND`, 404).
  bool get isCaseNotFound =>
      details?.statusCode == 404 || caseErrorCode == 'REPORT_CASE_NOT_FOUND';

  /// The message of a failed assignment.
  String assignmentMessage(AdminModerationLocalizations l10n) {
    if (isForbidden) return l10n.caseAssignErrorForbidden;
    return switch (caseErrorCode) {
      'ADMIN_REPORT_CASE_CLOSED' => l10n.caseAssignErrorClosed,
      'ADMIN_REPORT_ASSIGNEE_INVALID' => l10n.caseAssignErrorInvalid,
      'REPORT_CASE_NOT_FOUND' => l10n.caseNotFoundTitle,
      _ => l10n.caseAssignError,
    };
  }

  /// The message of a failed triage.
  String triageMessage(AdminModerationLocalizations l10n) {
    if (isForbidden) return l10n.caseTriageErrorForbidden;
    return switch (caseErrorCode) {
      'ADMIN_REPORT_CASE_CLOSED' => l10n.caseTriageErrorClosed,
      'REPORT_CASE_NOT_FOUND' => l10n.caseTriageErrorNotFound,
      _ => l10n.caseTriageError,
    };
  }

  /// Whether the event changed since the moderator saw it
  /// (`ADMIN_REPORT_TARGET_STATE_CONFLICT`).
  bool get isActionStateConflict =>
      caseErrorCode == 'ADMIN_REPORT_TARGET_STATE_CONFLICT';

  /// The message of a failed action. The rule and duration errors belong to
  /// their fields and are not read from here.
  String actionMessage(AdminModerationLocalizations l10n) {
    if (isForbidden) return l10n.caseActionErrorForbidden;
    if (this is NoConnectionFailure) return l10n.caseOfflineTitle;
    return switch (caseErrorCode) {
      'ADMIN_REPORT_CASE_CLOSED' => l10n.caseActionErrorClosed,
      'ADMIN_REPORT_TRIAGE_REQUIRED' => l10n.caseActionErrorTriageRequired,
      'ADMIN_REPORT_ACTION_NOT_REVERTIBLE' => l10n.caseActionErrorNotRevertible,
      'ADMIN_REPORT_ACTION_ALREADY_REVERTED' =>
        l10n.caseActionErrorAlreadyReverted,
      'ADMIN_REPORT_TARGET_NOT_FOUND' => l10n.caseActionErrorTargetNotFound,
      'ADMIN_REPORT_TARGET_TYPE_MISMATCH' => l10n.caseActionErrorTargetMismatch,
      'ADMIN_REPORT_TARGET_STATE_CONFLICT' => l10n.caseActionErrorConflict,
      'REPORT_CASE_NOT_FOUND' ||
      'REPORT_DECISION_NOT_FOUND' => l10n.caseActionErrorNotFound,
      _ => l10n.caseActionError,
    };
  }

  /// Whether the case changed since the moderator saw it, so a reply is no
  /// longer possible (`ADMIN_REPORT_REPLY_NOT_ALLOWED`,
  /// `ADMIN_REPORT_CASE_CLOSED`): the case page reloads it.
  bool get isReplyStale =>
      caseErrorCode == 'ADMIN_REPORT_REPLY_NOT_ALLOWED' ||
      caseErrorCode == 'ADMIN_REPORT_CASE_CLOSED';

  /// The message of a failed reply.
  String replyMessage(AdminModerationLocalizations l10n) {
    if (isForbidden) return l10n.caseReplyErrorForbidden;
    if (this is NoConnectionFailure) return l10n.caseOfflineTitle;
    return switch (caseErrorCode) {
      'ADMIN_REPORT_REPLY_NOT_ALLOWED' => l10n.caseReplyErrorNotAllowed,
      'ADMIN_REPORT_ACTION_REQUIRED' => l10n.caseReplyErrorActionRequired,
      'ADMIN_REPORT_TEMPLATE_NOT_FOUND' => l10n.caseReplyErrorTemplate,
      'ADMIN_REPORT_CASE_CLOSED' => l10n.caseReplyErrorClosed,
      'REPORT_CASE_NOT_FOUND' => l10n.caseActionErrorNotFound,
      'VALIDATION_ERROR' => l10n.caseReplyErrorInvalid,
      _ => l10n.caseReplyError,
    };
  }

  /// Whether the appeal can no longer be decided because it was decided or
  /// closed meanwhile (`ADMIN_REPORT_NOT_AN_APPEAL`,
  /// `ADMIN_REPORT_CASE_CLOSED`): the case page reloads it.
  bool get isAppealStale =>
      caseErrorCode == 'ADMIN_REPORT_NOT_AN_APPEAL' ||
      caseErrorCode == 'ADMIN_REPORT_CASE_CLOSED';

  /// Whether the appeal is of the caller's own S1 decision filed under 24
  /// hours ago (`ADMIN_REPORT_APPEAL_PAUSE_ACTIVE`, BRQ-13 A4).
  bool get isAppealPause => caseErrorCode == 'ADMIN_REPORT_APPEAL_PAUSE_ACTIVE';

  /// The time the server says the appeal can be decided from
  /// (`details.retry_at`).
  DateTime? get appealRetryAt {
    final failure = this;
    return failure is AdminApiFailure ? failure.retryAt : null;
  }

  /// The message of a failed appeal decision; [retryTime] is
  /// [appealRetryAt] written for the screen. The rule error belongs to its
  /// field and is not read from here.
  String appealMessage(AdminModerationLocalizations l10n, {String? retryTime}) {
    if (isForbidden) return l10n.caseAppealErrorForbidden;
    if (this is NoConnectionFailure) return l10n.caseOfflineTitle;
    return switch (caseErrorCode) {
      'ADMIN_REPORT_APPEAL_PAUSE_ACTIVE' =>
        retryTime == null
            ? l10n.caseAppealErrorPauseNoTime
            : l10n.caseAppealErrorPause(retryTime),
      'ADMIN_REPORT_NOT_AN_APPEAL' => l10n.caseAppealErrorNotAnAppeal,
      'ADMIN_REPORT_CASE_CLOSED' => l10n.caseAppealErrorClosed,
      'ADMIN_REPORT_TEMPLATE_NOT_FOUND' => l10n.caseReplyErrorTemplate,
      'REPORT_CASE_NOT_FOUND' => l10n.caseActionErrorNotFound,
      'VALIDATION_ERROR' => l10n.caseReplyErrorInvalid,
      _ => l10n.caseAppealError,
    };
  }

  /// Whether the invitation file can no longer be decided because it was
  /// decided meanwhile (`ADMIN_REPORT_FILE_ALREADY_DECIDED`): the page
  /// reloads it (BRQ-13 A24).
  bool get isFileStale => caseErrorCode == 'ADMIN_REPORT_FILE_ALREADY_DECIDED';

  /// Whether the invitation file is not there
  /// (`ADMIN_REPORT_FILE_NOT_FOUND`, 404).
  bool get isFileNotFound =>
      details?.statusCode == 404 ||
      caseErrorCode == 'ADMIN_REPORT_FILE_NOT_FOUND';

  /// The message of a failed file decision. The rule error belongs to its
  /// field and is not read from here.
  String fileMessage(AdminModerationLocalizations l10n) {
    if (isForbidden) return l10n.inviteFileErrorForbidden;
    if (this is NoConnectionFailure) return l10n.caseOfflineTitle;
    return switch (caseErrorCode) {
      'ADMIN_REPORT_FILE_ALREADY_DECIDED' => l10n.inviteFileErrorAlreadyDecided,
      'ADMIN_REPORT_DURATION_INVALID' => l10n.inviteFileErrorDuration,
      'ADMIN_REPORT_TEMPLATE_NOT_FOUND' => l10n.caseReplyErrorTemplate,
      'ADMIN_REPORT_FILE_NOT_FOUND' => l10n.inviteFileErrorNotFound,
      _ => l10n.inviteFileError,
    };
  }

  /// Whether the age check can no longer be decided because it was decided
  /// or ended meanwhile (`ADMIN_REPORT_AGE_CHECK_NOT_PENDING`): the case
  /// page reloads it (BRQ-13 A7).
  bool get isAgeCheckStale =>
      caseErrorCode == 'ADMIN_REPORT_AGE_CHECK_NOT_PENDING';

  /// The message of a failed age check decision. The rule error belongs to
  /// its field and is not read from here.
  String ageCheckMessage(AdminModerationLocalizations l10n) {
    if (isForbidden) return l10n.caseAgeCheckErrorForbidden;
    if (this is NoConnectionFailure) return l10n.caseOfflineTitle;
    return switch (caseErrorCode) {
      'ADMIN_REPORT_AGE_CHECK_NOT_PENDING' => l10n.caseAgeCheckErrorNotPending,
      'REPORT_DECISION_NOT_FOUND' => l10n.caseAgeCheckErrorNotFound,
      _ => l10n.caseAgeCheckError,
    };
  }

  /// The message of a failed police report record.
  String policeReportMessage(AdminModerationLocalizations l10n) {
    if (isForbidden) return l10n.casePoliceErrorForbidden;
    if (this is NoConnectionFailure) return l10n.caseOfflineTitle;
    return switch (caseErrorCode) {
      'REPORT_CASE_NOT_FOUND' => l10n.casePoliceErrorNotFound,
      'VALIDATION_ERROR' => l10n.casePoliceErrorInvalid,
      _ => l10n.casePoliceError,
    };
  }
}
