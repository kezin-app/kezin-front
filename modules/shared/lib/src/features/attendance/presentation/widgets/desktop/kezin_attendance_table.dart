import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/features/attendance/presentation/widgets/desktop/kezin_attendance_row.dart';

/// The texts of `KezinAttendanceTable` that are not row data: the table's
/// name for screen readers, the column titles and the dash for an empty
/// value. [actionsColumn] is null for a read-only tab: the column is not
/// drawn then.
@immutable
class KezinAttendanceTableLabels {
  const KezinAttendanceTableLabels({
    required this.tableLabel,
    required this.personColumn,
    required this.recordColumn,
    required this.methodsColumn,
    required this.createdByColumn,
    required this.correctionsColumn,
    required this.emptyValue,
    required this.noCorrections,
    this.actionsColumn,
  });

  final String tableLabel;
  final String personColumn;
  final String recordColumn;
  final String methodsColumn;

  /// Title of the column with who created the record and, under it, when.
  final String createdByColumn;
  final String correctionsColumn;
  final String emptyValue;

  /// Shown in the corrections cell of a row that has none.
  final String noCorrections;
  final String? actionsColumn;
}

/// `Product/Desktop/Attendance/AttendanceTable`: the Attendance tab of an
/// event in the Web Admin (admin app only), a `KezinTable` of
/// `KezinAttendanceRow`s: the Organizer's automatic record first, then
/// every participant, each with the record's methods, who created it and
/// when, and the earlier corrections (BRQ-13 S7 step 1, A20, A22, R13).
///
/// The columns fit the 1440 page with the sidebar open without a sideways
/// scroll: who created the record and when share one cell. The actions
/// column, when there is one, sits right after the record so the controls
/// stay in view when a narrower table does scroll.
///
/// The Organizer's row ([KezinAttendanceRow.lockedLabel]) is read-only, says
/// so under its status and has no control. The table is one semantics
/// container named by [KezinAttendanceTableLabels.tableLabel]; the
/// corrections of a row are one semantics node reading each line. Loading,
/// empty and error states are
/// `KezinTable`'s own.
class KezinAttendanceTable extends StatelessWidget {
  const KezinAttendanceTable({
    required this.rows,
    required this.labels,
    required this.empty,
    this.loading = false,
    this.error,
    this.header,
    super.key,
  });

  final List<KezinAttendanceRow> rows;
  final KezinAttendanceTableLabels labels;
  final KezinTableMessage empty;
  final KezinTableMessage? error;
  final bool loading;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final actionsColumn = labels.actionsColumn;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: labels.tableLabel,
      child: KezinTable<KezinAttendanceRow>(
        rows: rows,
        empty: empty,
        error: error,
        loading: loading,
        header: header,
        columns: [
          KezinTableColumn(
            label: labels.personColumn,
            width: 176,
            flex: 1,
            cellBuilder: (context, row) =>
                KezinTableCell.user(row.personLabel, image: row.personImage),
          ),
          KezinTableColumn(
            label: labels.recordColumn,
            width: 168,
            cellBuilder: (context, row) => KezinTableCell.custom(
              _Record(row: row),
            ),
          ),
          if (actionsColumn != null)
            KezinTableColumn(
              label: actionsColumn,
              width: 208,
              cellBuilder: (context, row) =>
                  KezinTableCell.actions(row.actions),
            ),
          KezinTableColumn(
            label: labels.methodsColumn,
            width: 152,
            flex: 1,
            cellBuilder: (context, row) =>
                KezinTableCell.text(row.methodsLabel ?? labels.emptyValue),
          ),
          KezinTableColumn(
            label: labels.createdByColumn,
            width: 192,
            flex: 1,
            cellBuilder: (context, row) => KezinTableCell.text(
              row.createdByLabel ?? labels.emptyValue,
              secondary: row.createdAtLabel,
            ),
          ),
          KezinTableColumn(
            label: labels.correctionsColumn,
            width: 184,
            flex: 3,
            cellBuilder: (context, row) => KezinTableCell.custom(
              _Corrections(
                lines: row.corrections,
                emptyLabel: labels.noCorrections,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The record's status and, on the Organizer's automatic record, the note
/// that it is locked: visible on a read-only tab too (A22).
class _Record extends StatelessWidget {
  const _Record({required this.row});

  final KezinAttendanceRow row;

  @override
  Widget build(BuildContext context) {
    final locked = row.lockedLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing4,
      children: [
        KezinStatusLabel(
          label: row.recordLabel,
          tone: row.hasRecord
              ? KezinStatusTone.success
              : KezinStatusTone.neutral,
        ),
        if (locked != null)
          Text(
            locked,
            style: context.kezinText.bodySmall?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _Corrections extends StatelessWidget {
  const _Corrections({required this.lines, required this.emptyLabel});

  final List<KezinAttendanceCorrectionLine> lines;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    if (lines.isEmpty) {
      return Text(
        emptyLabel,
        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing4,
      children: [
        for (final line in lines)
          Semantics(
            container: true,
            label: [
              line.actionLabel,
              line.actorLabel,
              line.timeLabel,
              ?line.reasonLabel,
              ?line.caseLabel,
            ].join(', '),
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${line.actionLabel} · ${line.actorLabel} · '
                    '${line.timeLabel}',
                    style: text.bodySmall?.copyWith(color: scheme.onSurface),
                  ),
                  if (line.reasonLabel case final reason?)
                    Text(
                      reason,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  if (line.caseLabel case final caseLabel?)
                    Text(
                      caseLabel,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
