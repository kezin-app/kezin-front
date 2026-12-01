part of 'place_list_bloc.dart';

@freezed
sealed class PlaceListEvent with _$PlaceListEvent {
  /// Loads (or reloads, after a failure) the places.
  const factory PlaceListEvent.started() = _Started;

  const factory PlaceListEvent.queryChanged(String query) = _QueryChanged;

  /// "Fits my category" on or off.
  const factory PlaceListEvent.categoryFilterToggled() = _CategoryFilterToggled;
}
