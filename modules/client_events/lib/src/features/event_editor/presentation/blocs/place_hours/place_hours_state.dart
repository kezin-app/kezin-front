part of 'place_hours_bloc.dart';

@freezed
sealed class PlaceHoursState with _$PlaceHoursState {
  const factory PlaceHoursState({
    /// The place, when it is closed at the event time or for the season.
    PlaceSummary? closedPlace,
  }) = _PlaceHoursState;
}
