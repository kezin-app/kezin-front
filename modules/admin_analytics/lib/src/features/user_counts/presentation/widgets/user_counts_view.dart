import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_failure_x.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_failure_banner.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_page_header.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_section_tabs.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/blocs/daily_counts/kz_daily_counts_bloc.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/blocs/summary/kz_user_count_summary_bloc.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/blocs/user_counts_export/kz_user_counts_export_bloc.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/widgets/kz_daily_counts_table.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/widgets/kz_user_count_summary_section.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The users from Kazakhstan (BRQ-13 S4, A13, R9, AC10), for Admins: the
/// regulator dashboard, the early warning above 80 000 average daily users,
/// the daily counts and their CSV. A `403` shows "Not available for your
/// role".
class UserCountsView extends StatelessWidget {
  const UserCountsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summaryBloc = context.read<KzUserCountSummaryBloc>();
    final dailyBloc = context.read<KzDailyCountsBloc>();
    final state = context.watch<KzUserCountSummaryBloc>().state;
    final dailyFailure = context.select<KzDailyCountsBloc, Failure?>(
      (bloc) => bloc.state.failure,
    );
    final failure = state.failure;
    if ((failure ?? dailyFailure)?.isForbidden ?? false) {
      return const Center(child: AdminNotAvailableState());
    }
    final summary = state.summary;
    return BlocListener<KzUserCountsExportBloc, KzUserCountsExportState>(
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
              title: l10n.userCountsTitle,
              description: l10n.userCountsDescription,
              tab: AnalyticsTab.userCounts,
              showUserCounts: true,
              refreshing: state.status.isLoading && summary != null,
              onRefresh: () {
                summaryBloc.add(const KzUserCountSummaryRefreshedEvent());
                dailyBloc.add(const KzDailyCountsRefreshedEvent());
              },
            ),
            if (failure != null)
              AnalyticsFailureBanner(
                failure: failure,
                onRetry: () =>
                    summaryBloc.add(const KzUserCountSummaryRefreshedEvent()),
              ),
            // A failed reload keeps the figures already on screen.
            if (summary != null) KzUserCountSummarySection(summary: summary),
            const KzDailyCountsTable(),
          ],
        ),
      ),
    );
  }
}
