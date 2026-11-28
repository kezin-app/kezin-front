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
}
