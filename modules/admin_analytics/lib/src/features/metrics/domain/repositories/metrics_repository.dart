import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:core/core.dart';

abstract interface class MetricsRepository {
  /// `admin_analytics_list_weekly_metrics`: every week of [period].
  FutureEither<WeeklyMetricsPage> listWeekly(AnalyticsPeriod period);

  /// `admin_analytics_list_event_metrics`: one page of events of [period].
  FutureEither<EventMetricsPage> listEvents({
    required AnalyticsPeriod period,
    required MetricsFilters filters,
    required int page,
  });

  /// `admin_analytics_export_metrics`: the CSV text of one block.
  FutureEither<String> exportCsv(MetricsExportRequest request);
}

/// How many events a page holds and how many weeks one request asks for.
abstract final class MetricsRules {
  static const eventsPageSize = 20;
  static const weeksLimit = 100;
}
