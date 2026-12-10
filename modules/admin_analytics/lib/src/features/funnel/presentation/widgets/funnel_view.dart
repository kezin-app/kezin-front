import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_failure_banner.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_page_header.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_period_field.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_section_tabs.dart';
import 'package:admin_analytics/src/features/funnel/presentation/blocs/counters/counters_bloc.dart';
import 'package:admin_analytics/src/features/funnel/presentation/blocs/funnel/funnel_bloc.dart';
import 'package:admin_analytics/src/features/funnel/presentation/widgets/counters_table.dart';
import 'package:admin_analytics/src/features/funnel/presentation/widgets/funnel_filters_bar.dart';
import 'package:admin_analytics/src/features/funnel/presentation/widgets/funnel_summary.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The funnel and the daily counters (BRQ-14 S4, R13; BRQ-13 R14): the sums
/// of event views, joins, confirmations and attendances of a period per day
/// and in total, and the anonymous counters behind them. The screen states
/// that "attended" counts participant Attendance Records only and that these
/// are counters, not people. Aggregates only; no CSV (no BRQ asks for one). A
/// `403` shows "Not available for your role".
class FunnelView extends StatelessWidget {
  const FunnelView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final funnel = context.read<FunnelBloc>();
    final counters = context.read<CountersBloc>();
    final state = context.watch<FunnelBloc>().state;
    final failure = state.failure;
    if (failure != null && failure.isForbidden) {
      return const Center(child: AdminNotAvailableState());
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(KezinSpacing.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing24,
        children: [
          AnalyticsPageHeader(
            title: l10n.funnelTitle,
            description: l10n.funnelDescription,
            tab: AnalyticsTab.funnel,
            showUserCounts: state.access.canViewUserCounts,
            refreshing: state.status.isLoading && state.loaded,
            onRefresh: () {
              funnel.add(const FunnelRefreshedEvent());
              counters.add(const CountersRefreshedEvent());
            },
          ),
          KezinBanner(title: l10n.funnelNoteTitle, message: l10n.funnelNote),
          Wrap(
            spacing: KezinSpacing.spacing16,
            runSpacing: KezinSpacing.spacing16,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              SizedBox(
                width: 320,
                child: AnalyticsPeriodField(
                  period: state.period,
                  onChanged: (period) {
                    funnel.add(FunnelPeriodChangedEvent(period));
                    counters.add(CountersPeriodChangedEvent(period));
                  },
                ),
              ),
              FunnelFiltersBar(
                filters: state.filters,
                onChanged: (filters) =>
                    funnel.add(FunnelFiltersChangedEvent(filters)),
              ),
            ],
          ),
          if (failure != null)
            AnalyticsFailureBanner(
              failure: failure,
              onRetry: () => funnel.add(const FunnelRefreshedEvent()),
            ),
          // A failed reload keeps the figures of the period on screen.
          if (failure == null || state.loaded)
            FunnelSummary(
              totals: state.totals,
              days: state.days,
              loading: state.status.isLoading && !state.loaded,
            ),
          const CountersTable(),
        ],
      ),
    );
  }
}
