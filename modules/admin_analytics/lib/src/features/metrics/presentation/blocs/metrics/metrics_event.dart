part of 'metrics_bloc.dart';

sealed class MetricsEvent extends Equatable {
  const MetricsEvent();

  @override
  List<Object?> get props => const [];
}

final class MetricsStartedEvent extends MetricsEvent {
  const MetricsStartedEvent();
}

/// Read the current page again (after a failure).
final class MetricsRefreshedEvent extends MetricsEvent {
  const MetricsRefreshedEvent();
}

final class MetricsPeriodChangedEvent extends MetricsEvent {
  const MetricsPeriodChangedEvent(this.period);

  final AnalyticsPeriod period;

  @override
  List<Object?> get props => [period];
}

final class MetricsFiltersChangedEvent extends MetricsEvent {
  const MetricsFiltersChangedEvent(this.filters);

  final MetricsFilters filters;

  @override
  List<Object?> get props => [filters];
}

final class MetricsEventsPageChangedEvent extends MetricsEvent {
  const MetricsEventsPageChangedEvent(this.page);

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [page];
}
