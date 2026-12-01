import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:admin_analytics/src/common/presentation/extensions/analytics_formatter.dart';
import 'package:admin_analytics/src/features/user_counts/domain/entities/kz_user_count_summary.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/ui_desktop.dart';

/// The regulator dashboard (BRQ-13 S4 step 2, A13, R9, AC10): the average
/// daily users of the last calendar month, the average monthly users over
/// the last months, the latest daily count, the method version and the
/// guest figure, which is labelled as an estimate. The early warning shows
/// when the server says the average is above the threshold. All figures are
/// the server's.
class KzUserCountSummarySection extends StatelessWidget {
  const KzUserCountSummarySection({required this.summary, super.key});

  final KzUserCountSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = AnalyticsFormatter(l10n);
    final averageDaily = summary.averageDailyLastMonth;
    final averageMonthly = summary.averageMonthlyLast6Months;
    final latestDay = summary.latestDay;
    final latestCount = summary.latestCount;
    final guests = summary.guestEstimate?.averageDaily;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        if (summary.thresholdExceeded)
          KezinBanner(
            tone: KezinBannerTone.warning,
            title: l10n.userCountsWarningTitle,
            message: l10n.userCountsWarningMessage(
              format.count(summary.alertThreshold),
            ),
          ),
        KezinCaseSection(
          title: l10n.userCountsSummaryTitle,
          child: KezinCaseFacts(
            minColumnWidth: 260,
            facts: [
              KezinCaseFact(
                label: l10n.userCountsAverageDaily(
                  format.month(summary.lastMonth),
                ),
                value: averageDaily == null
                    ? l10n.analyticsNone
                    : format.average(averageDaily),
              ),
              KezinCaseFact(
                label: l10n.userCountsAverageMonthly(summary.monthsIncluded),
                value: averageMonthly == null
                    ? l10n.analyticsNone
                    : format.average(averageMonthly),
              ),
              KezinCaseFact(
                label: latestDay == null
                    ? l10n.userCountsLatestNone
                    : l10n.userCountsLatest(format.dateString(latestDay)),
                value: latestCount == null
                    ? l10n.analyticsNone
                    : format.count(latestCount),
              ),
              KezinCaseFact(
                label: l10n.userCountsGuests,
                value: guests == null
                    ? l10n.analyticsNone
                    : l10n.userCountsGuestsValue(format.average(guests)),
              ),
              KezinCaseFact(
                label: l10n.userCountsMethod,
                value: summary.methodVersion,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
