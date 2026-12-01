import 'package:admin_analytics/src/common/domain/analytics/admin_analytics_events.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_analytics/src/features/metrics/domain/repositories/metrics_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class GetMetricsParams extends Equatable {
  const GetMetricsParams({
    required this.period,
    this.filters = const MetricsFilters(),
  });

  final AnalyticsPeriod period;
  final MetricsFilters filters;

  @override
  List<Object?> get props => [period, filters];
}

/// Reads the three blocks of the metrics screen for a period: the weeks and
/// the first page of events (BRQ-13 S8 steps 1-4). The server's figures are
/// shown as they are (R14).
@lazySingleton
class GetMetricsUseCase extends UseCase<MetricsOverview, GetMetricsParams> {
  GetMetricsUseCase(this._repository, this._guard);

  final MetricsRepository _repository;
  final AnalyticsAccessGuard _guard;

  @override
  FutureEither<MetricsOverview> call(GetMetricsParams params) async {
    final source = '$runtimeType.call';
    final access = _guard.check(source);
    final invalid = _guard.checkPeriod(source, params.period);
    final result = await access.fold<FutureEither<MetricsOverview>>(
      (failure) async => Left(failure),
      (granted) async {
        if (invalid != null) return Left(invalid);
        final weekly = await _repository.listWeekly(params.period);
        return weekly.fold<FutureEither<MetricsOverview>>(
          (failure) async => Left(failure),
          (weeks) async {
            final events = await _repository.listEvents(
              period: params.period,
              filters: params.filters,
              page: 1,
            );
            return events.map(
              (page) => MetricsOverview(
                weekly: weeks,
                events: page,
                access: granted,
              ),
            );
          },
        );
      },
    );
    AdminAnalyticsUseCaseEvent.track(
      'get_metrics',
      result.fold((failure) => failure, (_) => null),
      properties: {
        'weeks': result.fold((_) => 0, (o) => o.weekly.items.length),
        'filtered': !params.filters.isEmpty,
      },
    );
    return result;
  }
}
