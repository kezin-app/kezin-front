import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_labels_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_time_formatter.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_labels_x.dart';
import 'package:shared/ui_desktop.dart';

/// Turns cases of a list into the texts of `KezinCaseListRow`s. The
/// deadline is the case's own `due_at` from the server written as a local
/// date and time and as a distance from [now]; the list item carries no
/// overdue flag, so no marker is drawn here (open question for the architect
/// in `deferred-work.md`). Nothing is computed (BRQ-13 R1; NFR-11).
class CaseRowMapper {
  const CaseRowMapper({required this.l10n, required this.now});

  final AdminModerationLocalizations l10n;
  final DateTime now;

  List<KezinCaseListRow> rows(List<CaseListItem> items) => [
    for (final item in items) row(item),
  ];

  KezinCaseListRow row(CaseListItem item) {
    final severity = item.severity;
    final reporter = item.reporter;
    final time = ReportTimeFormatter(l10n: l10n, now: now);
    return KezinCaseListRow(
      id: item.caseId,
      caseNumberLabel: item.caseNumber,
      caseKindLabel: item.kind.label(l10n),
      statusLabel: item.status.label(l10n),
      severityLabel: severity == null ? l10n.queueNoSeverity : severity.code,
      severitySemanticLabel: severity?.spoken(l10n),
      targetLabel: '${item.targetType.label(l10n)}: ${item.targetTitle}',
      reporterLabel: switch (item.kind) {
        ReportCaseKind.eventReview => l10n.caseReporterNone,
        ReportCaseKind.staffReport => l10n.caseReporterStaff,
        _ => reporter?.displayName ?? l10n.caseReporterGuest,
      },
      deadline: switch (item.status) {
        ReportCaseStatus.answered ||
        ReportCaseStatus.closed => time.pastDeadline(item.dueAt),
        ReportCaseStatus.appealed when item.kind != ReportCaseKind.appeal =>
          time.pastDeadline(item.dueAt),
        // No reply follows a review or staff case once it is decided.
        ReportCaseStatus.decided
            when item.kind == ReportCaseKind.eventReview ||
                item.kind == ReportCaseKind.staffReport =>
          time.pastDeadline(item.dueAt),
        _ => time.deadline(item.dueAt),
      },
    );
  }
}
