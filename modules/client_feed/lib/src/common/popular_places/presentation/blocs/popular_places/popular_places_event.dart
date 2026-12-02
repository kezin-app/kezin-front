part of 'popular_places_bloc.dart';

@freezed
sealed class PopularPlacesEvent with _$PopularPlacesEvent {
  /// The empty city is shown: load the places.
  const factory PopularPlacesEvent.started() = _Started;
}
