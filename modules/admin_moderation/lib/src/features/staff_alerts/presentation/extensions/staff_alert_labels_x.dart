import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/common/config/constants/admin_moderation_navigation_paths.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert.dart';
import 'package:core/core.dart';
import 'package:shared/admin_navigation.dart';

extension StaffAlertTypeLabelX on StaffAlertType {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    StaffAlertType.caseDeadline80 => l10n.staffAlertTypeCaseDeadline80,
    StaffAlertType.caseOverdue => l10n.staffAlertTypeCaseOverdue,
    StaffAlertType.emergencyAdminActivity =>
      l10n.staffAlertTypeEmergencyAdminActivity,
    StaffAlertType.dailyUsersThreshold =>
      l10n.staffAlertTypeDailyUsersThreshold,
    StaffAlertType.incidentRegistered => l10n.staffAlertTypeIncidentRegistered,
    StaffAlertType.incidentDeadline75 => l10n.staffAlertTypeIncidentDeadline75,
    StaffAlertType.incidentOverdue => l10n.staffAlertTypeIncidentOverdue,
    StaffAlertType.deletionDueSoon => l10n.staffAlertTypeDeletionDueSoon,
    StaffAlertType.staffAccountLocked => l10n.staffAlertTypeStaffAccountLocked,
    StaffAlertType.ageReviewQueued => l10n.staffAlertTypeAgeReviewQueued,
    StaffAlertType.auditChainMismatch => l10n.staffAlertTypeAuditChainMismatch,
    StaffAlertType.unknown => l10n.staffAlertTypeUnknown,
  };
}

extension StaffAlertLinkX on StaffAlertLink {
  /// The path this link opens for [objectId]; null when the alert has no
  /// object that path needs.
  String? path(String? objectId) => switch (this) {
    StaffAlertLink.caseItem when objectId != null =>
      AdminModerationPaths.caseOf(objectId),
    StaffAlertLink.caseGroup when objectId != null =>
      AdminModerationNavigationPaths.groupOf(objectId),
    StaffAlertLink.incident when objectId != null =>
      AdminCompliancePaths.incidentOf(objectId),
    StaffAlertLink.user when objectId != null => AdminUsersPaths.profileOf(
      objectId,
    ),
    StaffAlertLink.userCount => AdminAnalyticsPaths.userCounts,
    StaffAlertLink.ageReviews => AdminModerationNavigationPaths.ageReviews,
    _ => null,
  };

  String label(AdminModerationLocalizations l10n) => switch (this) {
    StaffAlertLink.caseItem => l10n.staffAlertOpenCase,
    StaffAlertLink.caseGroup => l10n.staffAlertOpenCaseGroup,
    StaffAlertLink.incident => l10n.staffAlertOpenIncident,
    StaffAlertLink.user => l10n.staffAlertOpenUser,
    StaffAlertLink.userCount => l10n.staffAlertOpenUserCount,
    StaffAlertLink.ageReviews => l10n.staffAlertOpenAgeReviews,
  };
}

/// What the server's stable error codes of the alert operations say to staff.
extension StaffAlertFailureTextX on Failure {
  String? get staffAlertErrorCode {
    final failure = this;
    return failure is AdminApiFailure ? failure.errorCode : null;
  }

  /// The alert is gone (`ADMIN_STAFF_ALERT_NOT_FOUND`): the list reloads.
  bool get isStaffAlertGone =>
      staffAlertErrorCode == 'ADMIN_STAFF_ALERT_NOT_FOUND';

  String staffAlertMessage(AdminModerationLocalizations l10n) {
    if (isForbidden) return l10n.staffAlertErrorForbidden;
    if (this is NoConnectionFailure) return l10n.caseOfflineTitle;
    if (isStaffAlertGone) return l10n.staffAlertErrorNotFound;
    return l10n.staffAlertError;
  }
}
