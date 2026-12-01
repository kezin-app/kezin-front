import 'package:admin_compliance/gen/l10n/admin_compliance_localizations.dart';
import 'package:admin_compliance/src/common/config/router/admin_compliance_router.dart';
import 'package:admin_compliance/src/features/home/domain/entities/compliance_entry.dart';
import 'package:auto_route/auto_route.dart';

extension ComplianceEntryX on ComplianceEntry {
  String title(AdminComplianceLocalizations l10n) => switch (this) {
    ComplianceEntry.actionLog => l10n.complianceEntryActionLog,
    ComplianceEntry.accessLog => l10n.complianceEntryAccessLog,
    ComplianceEntry.incidents => l10n.complianceEntryIncidents,
    ComplianceEntry.legalDocuments => l10n.complianceEntryLegal,
    ComplianceEntry.appConfig => l10n.complianceEntryAppConfig,
    ComplianceEntry.serverConfig => l10n.complianceEntryServerConfig,
  };

  String description(AdminComplianceLocalizations l10n) => switch (this) {
    ComplianceEntry.actionLog => l10n.complianceEntryActionLogDescription,
    ComplianceEntry.accessLog => l10n.complianceEntryAccessLogDescription,
    ComplianceEntry.incidents => l10n.complianceEntryIncidentsDescription,
    ComplianceEntry.legalDocuments => l10n.complianceEntryLegalDescription,
    ComplianceEntry.appConfig => l10n.complianceEntryAppConfigDescription,
    ComplianceEntry.serverConfig => l10n.complianceEntryServerConfigDescription,
  };

  /// The screen the entry opens, on the section's own stack.
  PageRouteInfo get route => switch (this) {
    ComplianceEntry.actionLog => const AdminActionLogRoute(),
    ComplianceEntry.accessLog => const AdminAccessLogRoute(),
    ComplianceEntry.incidents => const AdminIncidentsRoute(),
    ComplianceEntry.legalDocuments => const AdminLegalDocumentsRoute(),
    ComplianceEntry.appConfig => const AdminAppConfigRoute(),
    ComplianceEntry.serverConfig => const AdminServerConfigRoute(),
  };
}
