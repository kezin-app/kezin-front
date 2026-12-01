import 'package:admin_analytics/src/common/domain/analytics/admin_analytics_events.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_analytics/src/features/metrics/domain/repositories/metrics_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ListEventMetricsParams extends Equatable {
  const ListEventMetricsParams({
    required this.period,
    required this.page,
    this.filters = const MetricsFilters(),
  });

  final AnalyticsPeriod period;
  final MetricsFilters filters;

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [period, filters, page];
}

/// Reads another page of the per-event table (BRQ-13 S8 step 3).
@lazySingleton
class ListEventMetricsUseCase
    extends UseCase<EventMetricsPage, ListEventMetricsParams> {
  ListEventMetricsUseCase(this._repository, this._guard);

  final MetricsRepository _repository;
  final AnalyticsAccessGuard _guard;

  @override
  FutureEither<EventMetricsPage> call(ListEventMetricsParams params) async {
    final source = '$runtimeType.call';
    final refused =
        _guard
            .check(source)
            .fold<Failure?>((failure) => failure, (_) => null) ??
        _guard.checkPeriod(source, params.period);
    if (refused != null) return Left(refused);
    final result = await _repository.listEvents(
      period: params.period,
      filters: params.filters,
      page: params.page < 1 ? 1 : params.page,
    );
    AdminAnalyticsUseCaseEvent.track(
      'list_event_metrics',
      result.fold((failure) => failure, (_) => null),
      properties: {'items': result.fold((_) => 0, (p) => p.items.length)},
    );
    return result;
  }
}
