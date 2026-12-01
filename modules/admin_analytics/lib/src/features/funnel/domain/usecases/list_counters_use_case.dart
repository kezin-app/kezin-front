import 'package:admin_analytics/src/common/domain/analytics/admin_analytics_events.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart';
import 'package:admin_analytics/src/features/funnel/domain/entities/funnel.dart';
import 'package:admin_analytics/src/features/funnel/domain/repositories/funnel_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ListCountersParams extends Equatable {
  const ListCountersParams({
    required this.period,
    this.filters = const CounterFilters(),
    this.sortKey = CounterSortKey.day,
    this.ascending = false,
    this.page = 1,
  });

  final AnalyticsPeriod period;
  final CounterFilters filters;
  final CounterSortKey sortKey;
  final bool ascending;

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [period, filters, sortKey, ascending, page];
}

/// Lists the daily anonymous counters of a period, sortable by day and count
/// (BRQ-14 S4 step 3, 4.7). Not for Support (Q-ADMIN-SUPPORT-1).
@lazySingleton
class ListCountersUseCase extends UseCase<CounterPage, ListCountersParams> {
  ListCountersUseCase(this._repository, this._guard);

  final FunnelRepository _repository;
  final AnalyticsAccessGuard _guard;

  @override
  FutureEither<CounterPage> call(ListCountersParams params) async {
    final source = '$runtimeType.call';
    final refused =
        _guard
            .check(source)
            .fold<Failure?>((failure) => failure, (_) => null) ??
        _guard.checkPeriod(source, params.period);
    if (refused != null) return Left(refused);
    final result = await _repository.listCounters(
      period: params.period,
      filters: params.filters,
      sortKey: params.sortKey,
      ascending: params.ascending,
      page: params.page < 1 ? 1 : params.page,
    );
    AdminAnalyticsUseCaseEvent.track(
      'list_counters',
      result.fold((failure) => failure, (_) => null),
      properties: {'items': result.fold((_) => 0, (p) => p.items.length)},
    );
    return result;
  }
}
