import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/ui/desktop/moderation/kezin_deadline_badge.dart';
import 'package:shared/src/ui/desktop/moderation/kezin_queue_row.dart';

/// The texts of `KezinQueueTable` that are not row data: the table's name for
/// screen readers, the column titles and the dash for an empty value.
@immutable
class KezinQueueTableLabels {
  const KezinQueueTableLabels({
    required this.tableLabel,
    required this.caseColumn,
    required this.kindColumn,
    required this.targetColumn,
    required this.categoryColumn,
    required this.severityColumn,
    required this.statusColumn,
    required this.reportsColumn,
    required this.assigneeColumn,
    required this.legalDeadlineColumn,
    required this.targetDeadlineColumn,
    required this.emptyValue,
  });

  final String tableLabel;
  final String caseColumn;
  final String kindColumn;
  final String targetColumn;
  final String categoryColumn;
  final String severityColumn;
  final String statusColumn;
  final String reportsColumn;
  final String assigneeColumn;
  final String legalDeadlineColumn;
  final String targetDeadlineColumn;
  final String emptyValue;
}

/// `Product/Desktop/Moderation/QueueTable`: the moderation queue of the Web
/// Admin (admin app only), a `KezinTable` of `KezinQueueRow`s in the order
/// the server sent them (nearest legal deadline first, so overdue items
/// lead). One row shows the item kind and case number, the case kind, the
/// target type and title, category, severity, status, number of reports,
/// assignee and the legal and target deadlines as `KezinDeadlineBadge`s
/// (BRQ-13 S1 step 1, A2, R1; NFR-11).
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
          width: 168,
          cellBuilder: (context, row) => KezinTableCell.custom(
            _CaseCell(row: row),
          ),
        ),
        KezinTableColumn(
          label: labels.kindColumn,
          width: 144,
          cellBuilder: (context, row) => KezinTableCell.text(row.caseKindLabel),
        ),
        KezinTableColumn(
          label: labels.targetColumn,
          width: 240,
          flex: 2,
          cellBuilder: (context, row) => KezinTableCell.custom(
            _TargetCell(row: row),
          ),
        ),
        KezinTableColumn(
          label: labels.categoryColumn,
          width: 160,
          cellBuilder: (context, row) => KezinTableCell.text(row.categoryLabel),
        ),
        KezinTableColumn(
          label: labels.severityColumn,
          width: 120,
          cellBuilder: (context, row) => KezinTableCell.text(row.severityLabel),
        ),
        KezinTableColumn(
          label: labels.statusColumn,
          width: 144,
          cellBuilder: (context, row) => KezinTableCell.status(
            KezinStatusLabel(label: row.statusLabel),
          ),
        ),
        KezinTableColumn(
          label: labels.reportsColumn,
          width: 96,
          alignment: KezinTableAlignment.end,
          cellBuilder: (context, row) =>
              KezinTableCell.text('${row.reportsCount}'),
        ),
        KezinTableColumn(
          label: labels.assigneeColumn,
          width: 160,
          cellBuilder: (context, row) => KezinTableCell.text(row.assigneeLabel),
        ),
        KezinTableColumn(
          label: labels.legalDeadlineColumn,
          width: 200,
          cellBuilder: (context, row) => KezinTableCell.custom(
            _DeadlineCell(
              name: labels.legalDeadlineColumn,
              deadline: row.legalDeadline,
            ),
          ),
        ),
        KezinTableColumn(
          label: labels.targetDeadlineColumn,
          width: 200,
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
      ],
    ),
  );
}

class _CaseCell extends StatelessWidget {
  const _CaseCell({required this.row});

  final KezinQueueRow row;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final emphasized = context.kezinTextEmphasized;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing2,
      children: [
        Text(
          row.caseNumberLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: emphasized.bodyMedium.copyWith(
            color: row.isOverdue ? scheme.error : scheme.onSurface,
          ),
        ),
        Text(
          row.itemKindLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _TargetCell extends StatelessWidget {
  const _TargetCell({required this.row});

  final KezinQueueRow row;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing2,
      children: [
        Text(
          row.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.bodyMedium?.copyWith(color: scheme.onSurface),
        ),
        Text(
          row.targetTypeLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _DeadlineCell extends StatelessWidget {
  const _DeadlineCell({required this.name, required this.deadline});

  final String name;
  final KezinQueueDeadline deadline;

  @override
  Widget build(BuildContext context) => KezinDeadlineBadge(
    deadlineLabel: name,
    relativeLabel: deadline.relativeLabel,
    absoluteLabel: deadline.absoluteLabel,
    tone: deadline.tone,
    markerLabel: deadline.markerLabel,
  );
}
