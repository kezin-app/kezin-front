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
        child: KezinTable<WeeklyMetric>(
          rows: weeks,
          loading: loading,
          empty: KezinTableMessage(
            title: l10n.metricsWeeklyEmptyTitle,
            description: l10n.metricsEmptyDescription,
          ),
          header: KezinTableHeader(
            title: l10n.metricsWeeklyTitle,
            description: l10n.metricsWeeklyDescription,
            actions: [
              if (onExport != null)
                KezinButton(
                  label: l10n.metricsExportCsv,
                  type: KezinButtonType.outlined,
                  size: KezinButtonSize.small,
                  expand: false,
                  loading: exporting,
                  semanticLabel: l10n.metricsExportWeeklySemantics,
                  onPressed: exporting ? null : onExport,
                ),
            ],
          ),
          columns: [
            KezinTableColumn<WeeklyMetric>(
              label: l10n.metricsColumnWeek,
              width: 240,
              flex: 1,
              cellBuilder: (context, row) =>
                  KezinTableCell.text(format.date(row.weekStart)),
            ),
            KezinTableColumn<WeeklyMetric>(
              label: l10n.metricsColumnAttended,
              width: 240,
              alignment: KezinTableAlignment.end,
              cellBuilder: (context, row) =>
                  KezinTableCell.text(format.count(row.attended)),
            ),
          ],
        ),
      ),
    );
  }
}
