import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_formatter.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_narrow_block.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';

/// Weekly Attended Participations by week, as the server counted them
/// (BRQ-13 S8 step 1, A23; BRQ-06 R7). The table adds nothing up.
class WeeklyMetricsTable extends StatelessWidget {
  const WeeklyMetricsTable({
    required this.weeks,
    required this.loading,
    this.onExport,
    this.exporting = false,
    super.key,
  });

  final List<WeeklyMetric> weeks;
  final bool loading;

  /// Null hides the export action (the role may not export).
  final VoidCallback? onExport;
  final bool exporting;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = AnalyticsFormatter(l10n);
    return AnalyticsNarrowBlock(
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: l10n.metricsWeeklyTableLabel,
        child: DsTable<WeeklyMetric>(
          rows: weeks,
          loading: loading,
          empty: DsTableMessage(
            title: l10n.metricsWeeklyEmptyTitle,
            description: l10n.metricsEmptyDescription,
          ),
          header: DsTableHeader(
            title: l10n.metricsWeeklyTitle,
            description: l10n.metricsWeeklyDescription,
            actions: [
              if (onExport != null)
                DsButton(
                  label: l10n.metricsExportCsv,
                  type: DsButtonType.outlined,
                  size: DsButtonSize.small,
                  expand: false,
                  loading: exporting,
                  semanticLabel: l10n.metricsExportWeeklySemantics,
                  onPressed: exporting ? null : onExport,
                ),
            ],
          ),
          columns: [
            DsTableColumn<WeeklyMetric>(
              label: l10n.metricsColumnWeek,
              width: 240,
              flex: 1,
              cellBuilder: (context, row) =>
                  DsTableCell.text(format.date(row.weekStart)),
            ),
            DsTableColumn<WeeklyMetric>(
              label: l10n.metricsColumnAttended,
              width: 240,
              alignment: DsTableAlignment.end,
              cellBuilder: (context, row) =>
                  DsTableCell.text(format.count(row.attended)),
            ),
          ],
        ),
      ),
    );
  }
}
