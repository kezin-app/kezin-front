part of 'place_hours_bloc.dart';

@freezed
sealed class PlaceHoursState with _$PlaceHoursState {
  const factory PlaceHoursState({
    /// The chosen catalog place with its hours on the event date; null for
    /// an address, before the answer and when it cannot be read.
    PlaceSummary? place,
  }) = _PlaceHoursState;

  const PlaceHoursState._();

  /// The place, when it is closed at the event time or for the season.
  PlaceSummary? get closedPlace {
    final place = this.place;
    return place != null && place.isClosedForEvent ? place : null;
  }
}
