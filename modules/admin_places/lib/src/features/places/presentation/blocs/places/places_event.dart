part of 'places_bloc.dart';

sealed class PlacesEvent extends Equatable {
  const PlacesEvent();

  @override
  List<Object?> get props => const [];
}

final class PlacesStartedEvent extends PlacesEvent {
  const PlacesStartedEvent();
}

/// Read the current page again (after a change or a failure).
final class PlacesRefreshedEvent extends PlacesEvent {
  const PlacesRefreshedEvent({this.requested = false});

  /// Whether the staff member pressed Refresh, so that button shows the
  /// loading state (an automatic reload after a change shows none).
  final bool requested;

  @override
  List<Object?> get props => [requested];
}

final class PlacesPageChangedEvent extends PlacesEvent {
  const PlacesPageChangedEvent(this.page);

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [page];
}

/// Sort by [key]; choosing the key already used flips the direction.
final class PlacesSortChangedEvent extends PlacesEvent {
  const PlacesSortChangedEvent(this.key);

  final PlaceSortKey key;

  @override
  List<Object?> get props => [key];
}

/// Narrow the list to active or archived places; null shows both.
final class PlacesStateFilterChangedEvent extends PlacesEvent {
  const PlacesStateFilterChangedEvent(this.state);

  final PlaceState? state;

  @override
  List<Object?> get props => [state];
}

/// Show only the places flagged as not confirmed for 90 days.
final class PlacesNotConfirmedFilterChangedEvent extends PlacesEvent {
  const PlacesNotConfirmedFilterChangedEvent({required this.only});

  final bool only;

  @override
  List<Object?> get props => [only];
}
