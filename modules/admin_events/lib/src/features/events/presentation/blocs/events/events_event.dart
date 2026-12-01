part of 'events_bloc.dart';

sealed class EventsEvent extends Equatable {
  const EventsEvent();

  @override
  List<Object?> get props => const [];
}

final class EventsStartedEvent extends EventsEvent {
  const EventsStartedEvent();
}

/// Read the current page again.
final class EventsRefreshedEvent extends EventsEvent {
  const EventsRefreshedEvent();
}

final class EventsPageChangedEvent extends EventsEvent {
  const EventsPageChangedEvent(this.page);

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [page];
}

/// A new search text or filters; the list goes back to the first page.
final class EventsFilterChangedEvent extends EventsEvent {
  const EventsFilterChangedEvent(this.filter);

  final EventFilter filter;

  @override
  List<Object?> get props => [filter];
}

/// A column header was activated: sort by it, or flip its direction.
final class EventsSortChangedEvent extends EventsEvent {
  const EventsSortChangedEvent(this.key);

  final EventSortKey key;

  @override
  List<Object?> get props => [key];
}
