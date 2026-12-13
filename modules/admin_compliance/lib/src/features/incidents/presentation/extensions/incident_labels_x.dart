import 'package:admin_compliance/gen/l10n/admin_compliance_localizations.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_labels_x.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';

extension IncidentStatusLabelX on IncidentStatus {
  String label(AdminComplianceLocalizations l10n) => switch (this) {
    IncidentStatus.open => l10n.incidentStatusOpen,
    IncidentStatus.contained => l10n.incidentStatusContained,
    IncidentStatus.authorityNotified => l10n.incidentStatusAuthorityNotified,
    IncidentStatus.usersNotified => l10n.incidentStatusUsersNotified,
    IncidentStatus.remediated => l10n.incidentStatusRemediated,
    IncidentStatus.closed => l10n.incidentStatusClosed,
  };

  /// A closed incident is calm, the others still ask for work; the label
  /// carries the meaning, the tone never does alone.
  KezinStatusTone get tone => switch (this) {
    IncidentStatus.open => KezinStatusTone.warning,
    IncidentStatus.contained ||
    IncidentStatus.authorityNotified ||
    IncidentStatus.usersNotified => KezinStatusTone.info,
    IncidentStatus.remediated => KezinStatusTone.success,
    IncidentStatus.closed => KezinStatusTone.neutral,
  };
}

extension IncidentClassificationLabelX on IncidentClassification {
  String label(AdminComplianceLocalizations l10n) => switch (this) {
    IncidentClassification.undetermined =>
      l10n.incidentClassificationUndetermined,
    IncidentClassification.personalDataBreach =>
      l10n.incidentClassificationPersonalDataBreach,
    IncidentClassification.notPersonalDataBreach =>
      l10n.incidentClassificationNotBreach,
  };
}

extension IncidentStepKindLabelX on IncidentStepKind {
  String label(AdminComplianceLocalizations l10n) => switch (this) {
    IncidentStepKind.contain => l10n.incidentStepKindContain,
    IncidentStepKind.assess => l10n.incidentStepKindAssess,
    IncidentStepKind.notifyAuthority => l10n.incidentStepKindNotifyAuthority,
    IncidentStepKind.notifyUsers => l10n.incidentStepKindNotifyUsers,
    IncidentStepKind.remediate => l10n.incidentStepKindRemediate,
    IncidentStepKind.document => l10n.incidentStepKindDocument,
    IncidentStepKind.note => l10n.incidentStepKindNote,
  };
}

extension IncidentNoticeAudienceLabelX on IncidentNoticeAudience {
  String label(AdminComplianceLocalizations l10n) => switch (this) {
    IncidentNoticeAudience.listedUsers => l10n.incidentNoticeAudienceListed,
    IncidentNoticeAudience.allActiveUsers => l10n.incidentNoticeAudienceAll,
  };
}

extension IncidentNoticeChannelLabelX on IncidentNoticeChannel {
  String label(AdminComplianceLocalizations l10n) => switch (this) {
    IncidentNoticeChannel.inApp => l10n.incidentChannelInApp,
    IncidentNoticeChannel.push => l10n.incidentChannelPush,
    IncidentNoticeChannel.sms => l10n.incidentChannelSms,
  };
}

/// What the server's stable codes of the incident operations say to staff.
extension IncidentFailureX on Failure {
  /// The address names no incident: an unknown id, or a malformed one, which
  /// the server refuses as invalid. There is nothing to retry.
  bool get isIncidentMissing => const {
    'INCIDENT_NOT_FOUND',
    'VALIDATION_FAILED',
  }.contains(complianceErrorCode);

  String incidentMessage(AdminComplianceLocalizations l10n) {
    if (details?.statusCode == 403) return l10n.complianceErrorForbidden;
    if (this is NoConnectionFailure) return l10n.complianceOfflineTitle;
    return switch (complianceErrorCode) {
      'INCIDENT_DISCOVERED_IN_FUTURE' => l10n.incidentErrorFutureDiscovery,
      'INCIDENT_NOT_FOUND' => l10n.incidentErrorNotFound,
      'INCIDENT_STEP_ORDER_INVALID' => l10n.incidentErrorStepOrder,
      'INCIDENT_CLASSIFICATION_REQUIRED' =>
        l10n.incidentErrorClassificationRequired,
      'INCIDENT_STEPS_INCOMPLETE' => l10n.incidentErrorStepsIncompleteGeneric,
      'INCIDENT_CLOSED' => l10n.incidentErrorClosed,
      'INCIDENT_NOTICE_TEXT_MISSING' => l10n.incidentErrorNoticeText,
      'VALIDATION_ERROR' => l10n.incidentErrorValidation,
      _ => l10n.complianceErrorDescription,
    };
  }
}
