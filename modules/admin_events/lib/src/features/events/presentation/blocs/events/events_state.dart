part of 'events_bloc.dart';

final class EventsState extends Equatable {
  const EventsState({
    this.status = const StateStatus.initial(),
    this.items = const [],
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.filter = EventFilter.none,
    this.loadedAt,
  });

  final StateStatus status;

  /// The loaded page; it stays while a reload runs or fails.
  final List<EventSummary> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;
  final EventFilter filter;
  final DateTime? loadedAt;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  EventsState copyWith({
    StateStatus? status,
    List<EventSummary>? items,
    int? page,
    int? totalPages,
    int? totalItems,
    EventFilter? filter,
    DateTime? loadedAt,
  }) => EventsState(
    status: status ?? this.status,
    items: items ?? this.items,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
    filter: filter ?? this.filter,
    loadedAt: loadedAt ?? this.loadedAt,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    page,
    totalPages,
    totalItems,
    filter,
    loadedAt,
  ];
}
