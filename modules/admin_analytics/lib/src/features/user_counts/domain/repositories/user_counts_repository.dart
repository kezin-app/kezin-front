import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/features/user_counts/domain/entities/kz_user_count_summary.dart';
import 'package:core/core.dart';

abstract interface class UserCountsRepository {
  /// `admin_analytics_get_kz_user_count_summary`.
  FutureEither<KzUserCountSummary> getSummary();

  /// `admin_analytics_list_kz_user_counts`: one page of daily counts, newest
  /// day first.
  FutureEither<KzDailyCountPage> listDailyCounts({
    required AnalyticsPeriod period,
    required int page,
  });

  /// `admin_analytics_export_kz_user_counts`: the CSV text with the columns
  /// `date,count` only (AC10).
  FutureEither<String> exportCsv(AnalyticsPeriod period);
}

abstract final class UserCountsRules {
  static const pageSize = 31;
}
