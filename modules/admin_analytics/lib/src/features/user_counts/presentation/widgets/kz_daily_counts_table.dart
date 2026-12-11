import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_failure_x.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_formatter.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_narrow_block.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_pagination.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_period_field.dart';
import 'package:admin_analytics/src/features/user_counts/domain/entities/kz_user_count_summary.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/blocs/daily_counts/kz_daily_counts_bloc.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/blocs/user_counts_export/kz_user_counts_export_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The daily counts of users from Kazakhstan of a period with the export
/// (BRQ-13 S4 steps 1 and 3, AC10): dates and counts only.
class KzDailyCountsTable extends StatelessWidget {
  const KzDailyCountsTable({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = AnalyticsFormatter(l10n);
    final bloc = context.read<KzDailyCountsBloc>();
    final state = context.watch<KzDailyCountsBloc>().state;
    final exporting = context
        .watch<KzUserCountsExportBloc>()
        .state
        .status
        .isLoading;
    final failure = state.failure;
    return AnalyticsNarrowBlock(
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: l10n.userCountsTableLabel,
        child: KezinTable<KzDailyCount>(
          rows: state.items,
          loading: state.status.isInitial || state.status.isLoading,
          empty: KezinTableMessage(
            title: l10n.userCountsEmptyTitle,
            description: l10n.analyticsEmptyDescription,
          ),
          error: failure == null
              ? null
              : KezinTableMessage(
                  title: failure.title(l10n),
                  description: failure.message(l10n),
                  actionLabel: l10n.analyticsRetry,
                  onAction: () => bloc.add(const KzDailyCountsRefreshedEvent()),
                ),
          pagination: state.totalPages <= 1
              ? null
              : AnalyticsPagination(
                  page: state.page,
                  totalPages: state.totalPages,
                  onChanged: (page) =>
                      bloc.add(KzDailyCountsPageChangedEvent(page)),
                ),
          header: KezinTableHeader(
            title: l10n.userCountsDailyTitle,
            description: l10n.userCountsDailyDescription,
            recordCount: failure == null ? state.totalItems : null,
            actions: [
              KezinButton(
                label: l10n.metricsExportCsv,
                type: KezinButtonType.outlined,
                size: KezinButtonSize.small,
                expand: false,
                loading: exporting,
                semanticLabel: l10n.userCountsExportSemantics,
                onPressed: exporting
                    ? null
                    : () => context.read<KzUserCountsExportBloc>().add(
                        KzUserCountsExportRequestedEvent(state.period),
                      ),
              ),
            ],
            filters: [
              AnalyticsPeriodField(
                period: state.period,
                onChanged: (period) =>
                    bloc.add(KzDailyCountsPeriodChangedEvent(period)),
              ),
            ],
          ),
          columns: [
            KezinTableColumn<KzDailyCount>(
              label: l10n.analyticsColumnDay,
              width: 240,
              flex: 1,
              cellBuilder: (context, row) =>
                  KezinTableCell.text(format.day(row.day)),
            ),
            KezinTableColumn<KzDailyCount>(
              label: l10n.userCountsColumnCount,
              width: 200,
              alignment: KezinTableAlignment.end,
              cellBuilder: (context, row) =>
                  KezinTableCell.text(format.count(row.count)),
            ),
          ],
        ),
      ),
    );
  }
}
