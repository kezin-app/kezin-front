part of 'counters_bloc.dart';

sealed class CountersEvent extends Equatable {
  const CountersEvent();

  @override
  List<Object?> get props => const [];
}

final class CountersStartedEvent extends CountersEvent {
  const CountersStartedEvent();
}

final class CountersRefreshedEvent extends CountersEvent {
  const CountersRefreshedEvent();
}

final class CountersPeriodChangedEvent extends CountersEvent {
  const CountersPeriodChangedEvent(this.period);

  final AnalyticsPeriod period;

  @override
  List<Object?> get props => [period];
}

final class CountersFiltersChangedEvent extends CountersEvent {
  const CountersFiltersChangedEvent(this.filters);

  final CounterFilters filters;

  @override
  List<Object?> get props => [filters];
}

/// Sort by [key]; the same key again flips the direction.
final class CountersSortChangedEvent extends CountersEvent {
  const CountersSortChangedEvent(this.key);

  final CounterSortKey key;

  @override
  List<Object?> get props => [key];
}

final class CountersPageChangedEvent extends CountersEvent {
  const CountersPageChangedEvent(this.page);

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [page];
}
