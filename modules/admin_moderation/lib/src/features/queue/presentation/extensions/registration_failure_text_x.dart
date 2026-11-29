import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:core/core.dart';
import 'package:shared/admin_navigation.dart';

/// What the server's stable error codes of registering a case say to staff
/// (never the message text of the server).
extension RegistrationFailureTextX on Failure {
  /// The server's `details.error_code`, if it sent one.
  String? get registrationErrorCode {
    final failure = this;
    return failure is AdminApiFailure ? failure.errorCode : null;
  }

  /// Whether the target was not found (`REPORT_TARGET_NOT_FOUND`).
  bool get isRegistrationTargetNotFound =>
      registrationErrorCode == 'REPORT_TARGET_NOT_FOUND';

  /// Whether the category cannot be used (`REPORT_CATEGORY_NOT_ALLOWED`).
  bool get isRegistrationCategoryNotAllowed =>
      registrationErrorCode == 'REPORT_CATEGORY_NOT_ALLOWED';

  /// Whether the target needs its id (`REPORT_TARGET_ID_REQUIRED`).
  bool get isRegistrationTargetIdRequired =>
      registrationErrorCode == 'REPORT_TARGET_ID_REQUIRED';

  /// The message of a failure that belongs to no field.
  String registrationMessage(AdminModerationLocalizations l10n) {
    if (isForbidden) return l10n.registerCaseErrorForbidden;
    if (this is NoConnectionFailure) return l10n.caseOfflineTitle;
    return switch (registrationErrorCode) {
      'VALIDATION_ERROR' => l10n.registerCaseErrorInvalid,
      _ => l10n.registerCaseError,
    };
  }
}
