import 'package:design_system/ui_desktop.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/features/admin/presentation/widgets/desktop/internal/kezin_two_line_cell.dart';
import 'package:shared/src/features/admin/presentation/widgets/desktop/kezin_deadline_badge.dart';
import 'package:shared/src/features/admin/presentation/widgets/desktop/kezin_queue_row.dart';

/// The texts of `KezinQueueTable` that are not row data: the table's name for
/// screen readers, the column titles and the dash for an empty value.
@immutable
class KezinQueueTableLabels {
  const KezinQueueTableLabels({
    required this.tableLabel,
    required this.caseColumn,
    required this.kindColumn,
    required this.targetColumn,
    required this.severityColumn,
    required this.statusColumn,
    required this.legalDeadlineColumn,
    required this.targetDeadlineColumn,
    required this.emptyValue,
  });

  final String tableLabel;
  final String caseColumn;

  /// The column of the case kind over its category.
  final String kindColumn;
  final String targetColumn;
  final String severityColumn;

  /// The column of the status over the assignee.
  final String statusColumn;
  final String legalDeadlineColumn;
  final String targetDeadlineColumn;
  final String emptyValue;
}

/// `Product/Desktop/Moderation/QueueTable`: the moderation queue of the Web
/// Admin (admin app only), a `KezinTable` of `KezinQueueRow`s in the order
/// the server sent them (nearest legal deadline first, so overdue items
/// lead). One row shows the case number and item kind, the legal and target
/// deadlines as `KezinDeadlineBadge`s, the target title with its type and
/// number of reports, the case kind and category, the severity, and the
/// status with the assignee (BRQ-13 S1 step 1, A2, R1; NFR-11).
///
/// The deadlines come right after the case, so they are in view at every
/// width, and the columns fit a 1440 window with the sidebar open. Every
/// row is high enough for a marked deadline, so the rows are even.
///
/// An overdue row has its case number in red with the badge's "Overdue"
/// label. The table is one semantics container named by
/// [KezinQueueTableLabels.tableLabel]; rows are reachable and opened by
/// keyboard through `KezinTable`. Loading, empty and error states and the
/// pagination are `KezinTable`'s own.
class KezinQueueTable extends StatelessWidget {
  const KezinQueueTable({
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

  final List<KezinQueueRow> rows;
  final KezinQueueTableLabels labels;
  final KezinTableMessage empty;
  final KezinTableMessage? error;
  final ValueChanged<KezinQueueRow>? onRowTap;
  final bool loading;
  final Widget? header;
  final Widget? pagination;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: labels.tableLabel,
    child: KezinTable<KezinQueueRow>(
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
          width: 128,
          cellBuilder: (context, row) => KezinTableCell.custom(
            KezinTwoLineCell(
              primary: row.caseNumberLabel,
              secondary: row.itemKindLabel,
              emphasized: true,
              isAlert: row.isOverdue,
            ),
          ),
        ),
        KezinTableColumn(
          label: labels.legalDeadlineColumn,
          width: 208,
          cellBuilder: (context, row) => KezinTableCell.custom(
            _DeadlineCell(
              name: labels.legalDeadlineColumn,
              deadline: row.legalDeadline,
            ),
          ),
        ),
        KezinTableColumn(
          label: labels.targetDeadlineColumn,
          width: 184,
          cellBuilder: (context, row) {
            final deadline = row.targetDeadline;
            return deadline == null
                ? KezinTableCell.text(labels.emptyValue)
                : KezinTableCell.custom(
                    _DeadlineCell(
                      name: labels.targetDeadlineColumn,
                      deadline: deadline,
                    ),
                  );
          },
        ),
        KezinTableColumn(
          label: labels.targetColumn,
          width: 168,
          flex: 2,
          cellBuilder: (context, row) => KezinTableCell.custom(
            KezinTwoLineCell(
              primary: row.title,
              secondary: [row.targetTypeLabel, ?row.reportsLabel].join(' · '),
            ),
          ),
        ),
        KezinTableColumn(
          label: labels.kindColumn,
          width: 160,
          flex: 1,
          cellBuilder: (context, row) => KezinTableCell.custom(
            KezinTwoLineCell(
              primary: row.caseKindLabel,
              secondary: row.categoryLabel,
            ),
          ),
        ),
        KezinTableColumn(
          label: labels.severityColumn,
          width: 120,
          cellBuilder: (context, row) => KezinTableCell.text(
            row.severityLabel,
            semanticLabel: row.severitySemanticLabel,
          ),
        ),
        KezinTableColumn(
          label: labels.statusColumn,
          width: 136,
          cellBuilder: (context, row) => KezinTableCell.custom(
            KezinTwoLineCell(
              primary: row.statusLabel,
              secondary: row.assigneeLabel,
            ),
          ),
        ),
      ],
    ),
  );
}

class _DeadlineCell extends StatelessWidget {
  const _DeadlineCell({required this.name, required this.deadline});

  /// The height of a marked deadline (times and marker): a row without one
  /// takes it too.
  static const double _minHeight = 56;

  final String name;
  final KezinQueueDeadline deadline;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: _minHeight),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: KezinDeadlineBadge(
        deadlineLabel: name,
        relativeLabel: deadline.relativeLabel,
        absoluteLabel: deadline.absoluteLabel,
        tone: deadline.tone,
        markerLabel: deadline.markerLabel,
      ),
    ),
  );
}
