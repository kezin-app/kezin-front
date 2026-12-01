import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/features/funnel/domain/entities/funnel.dart';
import 'package:core/core.dart';

abstract interface class FunnelRepository {
  /// `admin_analytics_get_funnel`: the sums per day and in total, as the
  /// server counted them.
  FutureEither<({FunnelSteps totals, List<FunnelDay> days})> getFunnel({
    required AnalyticsPeriod period,
    required FunnelFilters filters,
  });

  /// `admin_analytics_list_counters`: one page of the daily counters.
  FutureEither<CounterPage> listCounters({
    required AnalyticsPeriod period,
    required CounterFilters filters,
    required CounterSortKey sortKey,
    required bool ascending,
    required int page,
  });
}

abstract final class FunnelRules {
  static const countersPageSize = 25;
}
