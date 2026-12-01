part of 'incident_list_bloc.dart';

final class IncidentListState extends Equatable {
  const IncidentListState({
    this.status = const StateStatus.initial(),
    this.items = const [],
    this.query = const IncidentListQuery(),
    this.totalPages = 1,
    this.totalItems = 0,
  });

  final StateStatus status;

  /// The loaded page; it stays while a reload runs or fails.
  final List<IncidentSummary> items;
  final IncidentListQuery query;
  final int totalPages;
  final int totalItems;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  IncidentListState copyWith({
    StateStatus? status,
    List<IncidentSummary>? items,
    IncidentListQuery? query,
    int? totalPages,
    int? totalItems,
  }) => IncidentListState(
    status: status ?? this.status,
    items: items ?? this.items,
    query: query ?? this.query,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
  );

  @override
  List<Object?> get props => [status, items, query, totalPages, totalItems];
}
