import 'package:admin_analytics/src/features/user_counts/domain/entities/kz_user_count_summary.dart';
import 'package:admin_api/admin_api.dart' as api;

extension KzUserCountSummaryMapper
    on api.AdminAnalyticsKzUserCountSummaryResponse {
  KzUserCountSummary toEntity() {
    final estimate = guestEstimate;
    return KzUserCountSummary(
      lastMonth: lastMonth,
      averageDailyLastMonth: averageDailyLastMonth,
      averageMonthlyLast6Months: averageMonthlyLast6Months,
      monthsIncluded: monthsIncluded,
      latestDay: latestDay,
      latestCount: latestCount,
      alertThreshold: alertThreshold.value,
      thresholdExceeded: thresholdExceeded,
      guestEstimate: estimate == null
          ? null
          : KzGuestEstimate(
              averageDaily: estimate.averageDailyLastMonth,
              basis: estimate.basis,
            ),
      methodVersion: methodVersion,
    );
  }
}

extension KzDailyCountPageMapper on api.AdminAnalyticsKzDailyCountPageResponse {
  KzDailyCountPage toEntity() => KzDailyCountPage(
    items: [
      for (final item in items) KzDailyCount(day: item.day, count: item.count),
    ],
    page: pagination.page,
    totalPages: pagination.totalPages < 1 ? 1 : pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}
