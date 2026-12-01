part of 'place_location_search_bloc.dart';

sealed class PlaceLocationSearchEvent extends Equatable {
  const PlaceLocationSearchEvent();

  @override
  List<Object?> get props => const [];
}

final class PlaceLocationSearchSubmittedEvent extends PlaceLocationSearchEvent {
  const PlaceLocationSearchSubmittedEvent(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}
