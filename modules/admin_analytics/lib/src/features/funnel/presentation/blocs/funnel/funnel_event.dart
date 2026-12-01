part of 'funnel_bloc.dart';

sealed class FunnelEvent extends Equatable {
  const FunnelEvent();

  @override
  List<Object?> get props => const [];
}

final class FunnelStartedEvent extends FunnelEvent {
  const FunnelStartedEvent();
}

final class FunnelRefreshedEvent extends FunnelEvent {
  const FunnelRefreshedEvent();
}

final class FunnelPeriodChangedEvent extends FunnelEvent {
  const FunnelPeriodChangedEvent(this.period);

  final AnalyticsPeriod period;

  @override
  List<Object?> get props => [period];
}

final class FunnelFiltersChangedEvent extends FunnelEvent {
  const FunnelFiltersChangedEvent(this.filters);

  final FunnelFilters filters;

  @override
  List<Object?> get props => [filters];
}
