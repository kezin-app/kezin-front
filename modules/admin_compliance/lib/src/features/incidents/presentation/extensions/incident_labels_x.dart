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

/// What the server's stable codes of the incident operations say to staff.
extension IncidentFailureX on Failure {
  String incidentMessage(AdminComplianceLocalizations l10n) {
    if (details?.statusCode == 403) return l10n.complianceErrorForbidden;
    if (this is NoConnectionFailure) return l10n.complianceOfflineTitle;
    return switch (complianceErrorCode) {
      'INCIDENT_DISCOVERED_IN_FUTURE' => l10n.incidentErrorFutureDiscovery,
      'INCIDENT_NOT_FOUND' => l10n.incidentErrorNotFound,
      'VALIDATION_ERROR' => l10n.incidentErrorValidation,
      _ => l10n.complianceErrorDescription,
    };
  }
}
