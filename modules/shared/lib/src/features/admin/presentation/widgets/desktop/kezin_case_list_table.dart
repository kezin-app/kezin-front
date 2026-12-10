import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/features/admin/presentation/widgets/desktop/kezin_deadline_badge.dart';
import 'package:shared/src/features/admin/presentation/widgets/desktop/kezin_queue_row.dart';

/// One row of `KezinCaseListTable` (BRQ-13 S1 step 3, A3): the texts of a
/// case in the interface language. Rows are compared by identity (the table
/// keys its rows by them), so a screen builds them once per loaded page.
@immutable
class KezinCaseListRow {
  const KezinCaseListRow({
    required this.id,
    required this.caseNumberLabel,
    required this.caseKindLabel,
    required this.statusLabel,
    required this.severityLabel,
    required this.targetLabel,
    required this.reporterLabel,
    required this.deadline,
    this.reporterImage,
    this.severitySemanticLabel,
  });

  /// Tells the row apart for the caller (the case id).
  final String id;
  final String caseNumberLabel;
  final String caseKindLabel;
  final String statusLabel;
  final String severityLabel;

  /// What a screen reader says instead of [severityLabel] (`S1` is read
  /// as a level); null reads [severityLabel].
  final String? severitySemanticLabel;

  /// The target title and its type.
  final String targetLabel;

  /// The reporter's display name, or the caller's dash.
  final String reporterLabel;
  final ImageProvider? reporterImage;

  /// The case's own deadline as texts (the caller writes them from the
  /// server's `due_at`).
  final KezinQueueDeadline deadline;
}

/// The texts of `KezinCaseListTable` that are not row data.
@immutable
class KezinCaseListTableLabels {
  const KezinCaseListTableLabels({
    required this.tableLabel,
    required this.caseColumn,
    required this.kindColumn,
    required this.targetColumn,
    required this.reporterColumn,
    required this.statusColumn,
    required this.severityColumn,
    required this.deadlineColumn,
  });

  final String tableLabel;
  final String caseColumn;
  final String kindColumn;
  final String targetColumn;
  final String reporterColumn;
  final String statusColumn;
  final String severityColumn;
  final String deadlineColumn;
}

/// `Product/Desktop/Moderation/CaseListTable`: cases as a table of the Web
/// Admin (admin app only): the member cases of a case group, each with its
/// reporter, case number and own deadline (BRQ-13 A3), and the prior cases of
/// the reporter or the target's owner (S1 step 3). A `KezinTable` of
/// `KezinCaseListRow`s in the server's order; a row opens its case with
/// [onRowTap] and is reachable by keyboard.
///
/// The table is one semantics container named by
/// [KezinCaseListTableLabels.tableLabel]. Loading, empty and error states
/// and the pagination are `KezinTable`'s own.
class KezinCaseListTable extends StatelessWidget {
  const KezinCaseListTable({
    required this.rows,
    required this.labels,
    required this.empty,
    this.onRowTap,
    this.loading = false,
    this.error,
    this.header,
    this.pagination,
    super.key,
  });

  final List<KezinCaseListRow> rows;
  final KezinCaseListTableLabels labels;
  final KezinTableMessage empty;
  final KezinTableMessage? error;
  final ValueChanged<KezinCaseListRow>? onRowTap;
  final bool loading;
  final Widget? header;
  final Widget? pagination;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: labels.tableLabel,
    child: KezinTable<KezinCaseListRow>(
      rows: rows,
      empty: empty,
      error: error,
      loading: loading,
      header: header,
      pagination: pagination,
      onRowTap: onRowTap,
      columns: [
        KezinTableColumn(
          label: labels.caseColumn,
          width: 168,
          cellBuilder: (context, row) =>
              KezinTableCell.text(row.caseNumberLabel),
        ),
        KezinTableColumn(
          label: labels.reporterColumn,
          width: 200,
          flex: 1,
          cellBuilder: (context, row) =>
              KezinTableCell.user(row.reporterLabel, image: row.reporterImage),
        ),
        KezinTableColumn(
          label: labels.kindColumn,
          width: 144,
          cellBuilder: (context, row) => KezinTableCell.text(row.caseKindLabel),
        ),
        KezinTableColumn(
          label: labels.targetColumn,
          width: 200,
          flex: 1,
          cellBuilder: (context, row) => KezinTableCell.text(row.targetLabel),
        ),
        KezinTableColumn(
          label: labels.severityColumn,
          width: 112,
          cellBuilder: (context, row) => KezinTableCell.text(
            row.severityLabel,
            semanticLabel: row.severitySemanticLabel,
          ),
        ),
        KezinTableColumn(
          label: labels.statusColumn,
          width: 144,
          cellBuilder: (context, row) =>
              KezinTableCell.status(KezinStatusLabel(label: row.statusLabel)),
        ),
        KezinTableColumn(
          label: labels.deadlineColumn,
          width: 200,
          cellBuilder: (context, row) => KezinTableCell.custom(
            KezinDeadlineBadge(
              deadlineLabel: labels.deadlineColumn,
              relativeLabel: row.deadline.relativeLabel,
              absoluteLabel: row.deadline.absoluteLabel,
              tone: row.deadline.tone,
              markerLabel: row.deadline.markerLabel,
            ),
          ),
        ),
      ],
    ),
  );
}
