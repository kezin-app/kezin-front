import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_failure_x.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_formatter.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_failure_banner.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_page_header.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_pagination.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_period_field.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_section_tabs.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_analytics/src/features/metrics/presentation/blocs/metrics/metrics_bloc.dart';
import 'package:admin_analytics/src/features/metrics/presentation/blocs/metrics_export/metrics_export_bloc.dart';
import 'package:admin_analytics/src/features/metrics/presentation/widgets/event_metrics_table.dart';
import 'package:admin_analytics/src/features/metrics/presentation/widgets/metrics_filters_bar.dart';
import 'package:admin_analytics/src/features/metrics/presentation/widgets/weekly_metrics_table.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The metrics screen (BRQ-13 S8, R14, A23, AC18, AC19): three blocks for a
/// period - Weekly Attended Participations by week, and the Attendance Rate
/// and Fill Rate of each event - with the time of the last recalculation.
/// The figures are the server's; the screen computes no formula and shows
/// no name, phone number, user id or profile link. Admins export a block as
/// CSV; a `403` shows "Not available for your role".
class MetricsView extends StatelessWidget {
  const MetricsView({super.key});

  MetricsExportRequest _request(MetricsState state, MetricsExportBlock block) =>
      MetricsExportRequest(
        block: block,
        from: state.period.fromParam,
        to: state.period.toParam,
        filters: state.filters,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<MetricsBloc>();
    final state = context.watch<MetricsBloc>().state;
    final exportState = context.watch<MetricsExportBloc>().state;
    final failure = state.failure;
    if (failure != null && failure.isForbidden) {
      return const Center(child: AdminNotAvailableState());
    }
    final format = AnalyticsFormatter(l10n);
    final loading = state.status.isLoading;
    final recalculated = state.lastRecalculatedAt;
    final exporting = exportState.status.isLoading;
    final canExport = state.access.canExport;
    // A failed reload keeps the figures of the period on screen.
    final showTables = failure == null || state.loaded;
    return BlocListener<MetricsExportBloc, MetricsExportState>(
      listenWhen: (previous, current) =>
          previous.status != current.status && !current.status.isLoading,
      listener: (context, exportState) {
        final exportFailure = exportState.failure;
        KezinSnackbar.show(
          context,
          message: exportFailure == null
              ? l10n.analyticsExported
              : exportFailure.isForbidden
              ? l10n.analyticsExportForbidden
              : exportFailure.isRangeInvalid
              ? l10n.analyticsErrorRange
              : l10n.analyticsExportFailed,
          tone: exportFailure == null
              ? KezinSnackbarTone.success
              : KezinSnackbarTone.error,
        );
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(KezinSpacing.spacing24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing24,
          children: [
            AnalyticsPageHeader(
              title: l10n.metricsTitle,
              description: l10n.metricsDescription,
              tab: AnalyticsTab.metrics,
              showUserCounts: state.access.canViewUserCounts,
              refreshing: loading && state.loaded,
              onRefresh: () => bloc.add(const MetricsRefreshedEvent()),
              note: recalculated == null
                  ? null
                  : l10n.metricsLastRecalculated(format.dateTime(recalculated)),
            ),
            Wrap(
              spacing: KezinSpacing.spacing16,
              runSpacing: KezinSpacing.spacing16,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                SizedBox(
                  width: 380,
                  child: AnalyticsPeriodField(
                    period: state.period,
                    onChanged: (AnalyticsPeriod period) =>
                        bloc.add(MetricsPeriodChangedEvent(period)),
                  ),
                ),
                MetricsFiltersBar(
                  filters: state.filters,
                  onChanged: (filters) =>
                      bloc.add(MetricsFiltersChangedEvent(filters)),
                ),
              ],
            ),
            if (failure != null)
              AnalyticsFailureBanner(
                failure: failure,
                onRetry: () => bloc.add(const MetricsRefreshedEvent()),
              ),
            if (showTables) ...[
              WeeklyMetricsTable(
                weeks: state.weekly,
                loading: loading && !state.loaded,
                exporting:
                    exporting && exportState.block == MetricsExportBlock.weekly,
                onExport: canExport
                    ? () => context.read<MetricsExportBloc>().add(
                        MetricsExportRequestedEvent(
                          _request(state, MetricsExportBlock.weekly),
                        ),
                      )
                    : null,
              ),
              EventMetricsTable(
                kind: EventMetricsKind.attendance,
                events: state.events,
                loading: loading && !state.loaded,
                exporting:
                    exporting && exportState.block == MetricsExportBlock.events,
                onExport: canExport
                    ? () => context.read<MetricsExportBloc>().add(
                        MetricsExportRequestedEvent(
                          _request(state, MetricsExportBlock.events),
                        ),
                      )
                    : null,
              ),
              EventMetricsTable(
                kind: EventMetricsKind.fill,
                events: state.events,
                loading: loading && !state.loaded,
                pagination: state.totalPages <= 1
                    ? null
                    : AnalyticsPagination(
                        page: state.page,
                        totalPages: state.totalPages,
                        onChanged: (page) =>
                            bloc.add(MetricsEventsPageChangedEvent(page)),
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
