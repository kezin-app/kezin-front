import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

/// The snackbar text of a failed report, by `details.error_code`, never by
/// the server's message text.
extension ReportFailureTextX on Failure {
  String reportMessage(BuildContext context) {
    final l10n = context.l10n;
    return switch (details?.errorCode) {
      'CANNOT_REPORT_OWN_CONTENT' => l10n.reportFormErrorOwnContent,
      'REPORT_TARGET_NOT_FOUND' => l10n.reportFormErrorTargetNotFound,
      'REPORT_CATEGORY_NOT_ALLOWED' ||
      'REPORT_IMAGE_RIGHTS_TARGET_INVALID' => l10n.reportFormErrorCategory,
      _ => l10n.reportFormErrorGeneric,
    };
  }

  /// The snackbar text of a failed appeal.
  String appealMessage(BuildContext context) {
    final l10n = context.l10n;
    return switch (details?.errorCode) {
      'REPORT_APPEAL_WINDOW_CLOSED' => l10n.appealErrorWindowClosed,
      'REPORT_APPEAL_ALREADY_FILED' => l10n.appealErrorAlreadyFiled,
      'REPORT_APPEAL_NOT_ALLOWED' ||
      'REPORT_APPEAL_SUBJECT_NOT_FOUND' => l10n.appealErrorNotAllowed,
      _ =>
        this is NoConnectionFailure
            ? l10n.appealErrorOffline
            : l10n.reportFormErrorGeneric,
    };
  }
}
