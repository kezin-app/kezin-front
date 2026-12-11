import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_labels_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_time_formatter.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// Every report of the file with its date, case number, reporter and own
/// legal deadline, as the server sent them (BRQ-13 S9 step 2, R15, A24). The
/// reporter shows to staff only. A row opens the case.
class InvitationFileReportsSection extends StatefulWidget {
  const InvitationFileReportsSection({
    required this.reports,
    required this.now,
    super.key,
  });

  final List<InvitationFileReport> reports;
  final DateTime now;

  @override
  State<InvitationFileReportsSection> createState() =>
      _InvitationFileReportsSectionState();
}

class _InvitationFileReportsSectionState
    extends State<InvitationFileReportsSection> {
  List<KezinCaseListRow> _rows = const [];
  Object? _builtFrom;
  Locale? _builtLocale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    // Rows are rebuilt only for new reports or a new language: the table keys
    // its rows by identity, so a stable list keeps keyboard focus.
    if (!identical(_builtFrom, widget.reports) || _builtLocale != locale) {
      _builtFrom = widget.reports;
      _builtLocale = locale;
      final time = ReportTimeFormatter(l10n: l10n, now: widget.now);
      _rows = [
        for (final report in widget.reports)
          KezinCaseListRow(
            id: report.caseId,
            caseNumberLabel: report.caseNumber,
            caseKindLabel: ReportCaseKind.report.label(l10n),
            receivedLabel: time.dateTime(report.createdAt),
            statusLabel: report.status.label(l10n),
            targetLabel: report.eventTitle ?? l10n.queueEmptyValue,
            reporterLabel:
                report.reporter?.displayName ?? l10n.caseReporterGuest,
            deadline: time.deadline(report.dueAt),
          ),
      ];
    }
    return KezinCaseSection(
      title: l10n.inviteFileSectionReports,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          KezinBanner(title: l10n.inviteFileReportsNote),
          KezinCaseListTable(
            rows: _rows,
            labels: KezinCaseListTableLabels(
              tableLabel: l10n.inviteFileReportsTableLabel,
              caseColumn: l10n.queueColumnCase,
              receivedColumn: l10n.inviteFileFactOpened,
              targetColumn:
                  widget.reports.any((report) => report.eventTitle != null)
                  ? l10n.queueColumnTarget
                  : null,
              reporterColumn: l10n.caseListColumnReporter,
              statusColumn: l10n.queueColumnStatus,
              deadlineColumn: l10n.queueColumnLegalDeadline,
            ),
            empty: KezinTableMessage(
              title: l10n.inviteFileReportsEmptyTitle,
              description: l10n.inviteFileReportsEmptyDescription,
            ),
            onRowTap: (row) =>
                context.openAdminPath(AdminModerationPaths.caseOf(row.id)),
          ),
        ],
      ),
    );
  }
}
