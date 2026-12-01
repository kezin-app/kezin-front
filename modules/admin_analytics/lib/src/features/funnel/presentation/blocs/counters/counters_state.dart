part of 'counters_bloc.dart';

final class CountersState extends Equatable {
  const CountersState({
    required this.period,
    this.status = const StateStatus.initial(),
    this.filters = const CounterFilters(),
    this.sortKey = CounterSortKey.day,
    this.ascending = false,
    this.items = const [],
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
  });

  final StateStatus status;
  final AnalyticsPeriod period;
  final CounterFilters filters;
  final CounterSortKey sortKey;
  final bool ascending;

  /// The loaded page; it stays while a reload runs or fails.
  final List<Counter> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  CountersState copyWith({
    StateStatus? status,
    AnalyticsPeriod? period,
    CounterFilters? filters,
    CounterSortKey? sortKey,
    bool? ascending,
    List<Counter>? items,
    int? page,
    int? totalPages,
    int? totalItems,
  }) => CountersState(
    status: status ?? this.status,
    period: period ?? this.period,
    filters: filters ?? this.filters,
    sortKey: sortKey ?? this.sortKey,
    ascending: ascending ?? this.ascending,
    items: items ?? this.items,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
  );

  @override
  List<Object?> get props => [
    status,
    period,
    filters,
    sortKey,
    ascending,
    items,
    page,
    totalPages,
    totalItems,
  ];
}
