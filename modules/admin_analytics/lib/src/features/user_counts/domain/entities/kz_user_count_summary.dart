import 'package:admin_analytics/src/common/domain/entities/analytics_access.dart';
import 'package:equatable/equatable.dart';

/// The guest figure, which is an estimate by device (BRQ-13 R9).
class KzGuestEstimate extends Equatable {
  const KzGuestEstimate({required this.averageDaily, required this.basis});

  /// Average daily guests of the last calendar month, null when unknown.
  final num? averageDaily;

  /// How the server estimates it.
  final String basis;

  @override
  List<Object?> get props => [averageDaily, basis];
}

/// The regulator dashboard of users from Kazakhstan, as the server worked it
/// out on the backend of the app (BRQ-13 S4 step 2, A13, R9, AC10). The client adds
/// nothing up and compares nothing with the threshold.
class KzUserCountSummary extends Equatable {
  const KzUserCountSummary({
    required this.lastMonth,
    required this.averageDailyLastMonth,
    required this.averageMonthlyLast6Months,
    required this.monthsIncluded,
    required this.latestDay,
    required this.latestCount,
    required this.alertThreshold,
    required this.thresholdExceeded,
    required this.guestEstimate,
    required this.methodVersion,
  });

  /// `YYYY-MM` of the calendar month the daily average covers.
  final String lastMonth;
  final num? averageDailyLastMonth;
  final num? averageMonthlyLast6Months;

  /// How many complete months the monthly average covers (up to 6).
  final int monthsIncluded;

  /// `YYYY-MM-DD`, or null before the first daily count.
  final String? latestDay;
  final int? latestCount;

  /// The early-warning threshold of average daily users (A13).
  final int alertThreshold;

  /// The server's early-warning state (A13).
  final bool thresholdExceeded;
  final KzGuestEstimate? guestEstimate;
  final String methodVersion;

  @override
  List<Object?> get props => [
    lastMonth,
    averageDailyLastMonth,
    averageMonthlyLast6Months,
    monthsIncluded,
    latestDay,
    latestCount,
    alertThreshold,
    thresholdExceeded,
    guestEstimate,
    methodVersion,
  ];
}

/// The count of one day from the 00:15 Almaty job (BRQ-13 S4 step 1). Dates
/// and counts only.
class KzDailyCount extends Equatable {
  const KzDailyCount({required this.day, required this.count});

  /// `YYYY-MM-DD`.
  final String day;
  final int count;

  @override
  List<Object?> get props => [day, count];
}

class KzDailyCountPage extends Equatable {
  const KzDailyCountPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
  });

  final List<KzDailyCount> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  @override
  List<Object?> get props => [items, page, totalPages, totalItems];
}

/// The summary with what the signed-in role may do.
class KzUserCountOverview extends Equatable {
  const KzUserCountOverview({required this.summary, required this.access});

  final KzUserCountSummary summary;
  final AnalyticsAccess access;

  @override
  List<Object?> get props => [summary, access];
}
