import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_formatter.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_labels_x.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_analytics/src/features/metrics/presentation/extensions/metrics_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';

/// Which figures of an event the table shows.
enum EventMetricsKind {
  /// Participant records ÷ confirmations (BRQ-06 R8).
  attendance,

  /// Participants at start ÷ capacity (BRQ-06 R9).
  fill,
}

/// The per-event table of one rate (BRQ-13 S8 steps 1-3, A23). It shows only
/// the event ID, type, category, start date, recording status and the numbers
/// of the formula: no names, phone numbers, user ids or profile links
/// (R14, AC19). The rate is the server's; an event with no confirmations
/// shows "n/a" and one that is not recorded shows its status and no rate.
class EventMetricsTable extends StatelessWidget {
  const EventMetricsTable({
    required this.kind,
    required this.events,
    required this.loading,
    this.onExport,
    this.exporting = false,
    this.pagination,
    super.key,
  });

  final EventMetricsKind kind;
  final List<EventMetric> events;
  final bool loading;

  /// Null hides the export action (the role may not export, or the block
  /// has none).
  final VoidCallback? onExport;
  final bool exporting;
  final Widget? pagination;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = AnalyticsFormatter(l10n);
    final isAttendance = kind == EventMetricsKind.attendance;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: isAttendance
          ? l10n.metricsAttendanceTableLabel
          : l10n.metricsFillTableLabel,
      child: KezinTable<EventMetric>(
        rows: events,
        loading: loading,
        empty: KezinTableMessage(
          title: l10n.metricsEventsEmptyTitle,
          description: l10n.metricsEmptyDescription,
        ),
        pagination: pagination,
        header: KezinTableHeader(
          title: isAttendance
              ? l10n.metricsAttendanceTitle
              : l10n.metricsFillTitle,
          description: isAttendance
              ? l10n.metricsAttendanceDescription
              : l10n.metricsFillDescription,
          actions: [
            if (onExport != null)
              KezinButton(
                label: l10n.metricsExportCsv,
                type: KezinButtonType.outlined,
                size: KezinButtonSize.small,
                expand: false,
                loading: exporting,
                semanticLabel: l10n.metricsExportEventsSemantics,
                onPressed: exporting ? null : onExport,
              ),
          ],
        ),
        columns: [
          KezinTableColumn<EventMetric>(
            label: l10n.metricsColumnEventId,
            width: 304,
            cellBuilder: (context, row) => KezinTableCell.text(row.eventId),
          ),
          KezinTableColumn<EventMetric>(
            label: l10n.metricsColumnType,
            width: 112,
            cellBuilder: (context, row) =>
                KezinTableCell.text(row.type.label(l10n)),
          ),
          KezinTableColumn<EventMetric>(
            label: l10n.metricsColumnCategory,
            width: 144,
            cellBuilder: (context, row) =>
                KezinTableCell.text(row.category.name),
          ),
          KezinTableColumn<EventMetric>(
            label: l10n.metricsColumnStart,
            width: 144,
            cellBuilder: (context, row) =>
                KezinTableCell.text(format.date(row.startAt.toLocal())),
          ),
          KezinTableColumn<EventMetric>(
            label: l10n.metricsColumnRecording,
            width: 176,
            cellBuilder: (context, row) => KezinTableCell.status(
              KezinStatusLabel(label: row.recordingStatus.label(l10n)),
            ),
          ),
          if (isAttendance) ...[
            KezinTableColumn<EventMetric>(
              label: l10n.metricsColumnRecords,
              width: 160,
              alignment: KezinTableAlignment.end,
              cellBuilder: (context, row) => KezinTableCell.text(
                row.recordingStatus == MetricsRecordingStatus.recorded
                    ? format.count(row.participantRecords)
                    : l10n.analyticsNone,
              ),
            ),
            KezinTableColumn<EventMetric>(
              label: l10n.metricsColumnConfirmations,
              width: 160,
              alignment: KezinTableAlignment.end,
              cellBuilder: (context, row) =>
                  KezinTableCell.text(format.optionalCount(row.confirmations)),
            ),
            KezinTableColumn<EventMetric>(
              label: l10n.metricsColumnAttendanceRate,
              width: 160,
              alignment: KezinTableAlignment.end,
              cellBuilder: (context, row) => KezinTableCell.text(
                row.recordingStatus == MetricsRecordingStatus.recorded
                    ? format.percent(row.attendanceRatePercent)
                    : l10n.analyticsNone,
              ),
            ),
          ] else ...[
            KezinTableColumn<EventMetric>(
              label: l10n.metricsColumnAtStart,
              width: 176,
              alignment: KezinTableAlignment.end,
              cellBuilder: (context, row) => KezinTableCell.text(
                format.optionalCount(row.participantsAtStart),
              ),
            ),
            KezinTableColumn<EventMetric>(
              label: l10n.metricsColumnCapacity,
              width: 128,
              alignment: KezinTableAlignment.end,
              cellBuilder: (context, row) =>
                  KezinTableCell.text(format.count(row.capacity)),
            ),
            KezinTableColumn<EventMetric>(
              label: l10n.metricsColumnFillRate,
              width: 144,
              alignment: KezinTableAlignment.end,
              cellBuilder: (context, row) => KezinTableCell.text(
                row.recordingStatus == MetricsRecordingStatus.recorded
                    ? format.percent(row.fillRatePercent)
                    : l10n.analyticsNone,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
