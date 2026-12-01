import 'package:admin_compliance/gen/l10n/admin_compliance_localizations.dart';
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_entry.dart';

extension AccessKindLabelX on AccessKind {
  String label(AdminComplianceLocalizations l10n) => switch (this) {
    AccessKind.profileView => l10n.accessKindProfileView,
    AccessKind.caseView => l10n.accessKindCaseView,
    AccessKind.eventView => l10n.accessKindEventView,
    AccessKind.blocksView => l10n.accessKindBlocksView,
    AccessKind.invitationFileView => l10n.accessKindInvitationFileView,
    AccessKind.phoneSearch => l10n.accessKindPhoneSearch,
    AccessKind.dataExport => l10n.accessKindDataExport,
    AccessKind.deletion => l10n.accessKindDeletion,
    AccessKind.csvExport => l10n.accessKindCsvExport,
    AccessKind.accessLogView => l10n.accessKindAccessLogView,
    AccessKind.unknown => l10n.accessKindUnknown,
  };
}
