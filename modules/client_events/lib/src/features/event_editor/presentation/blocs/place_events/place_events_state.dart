part of 'place_events_bloc.dart';

@freezed
sealed class PlaceEventsState with _$PlaceEventsState {
  const factory PlaceEventsState({
    /// The loaded events, nearest start first; empty until the first page
    /// arrives, when it fails and when the place has none.
    @Default(<PlaceEvent>[]) List<PlaceEvent> events,

    /// The last loaded page; 0 before the first one.
    @Default(0) int page,
    @Default(true) bool hasNext,
    @Default(0) int total,

    /// The saved state of the cards toggled here, by event id; it wins over
    /// the state the card was loaded with.
    @Default(<String, bool>{}) Map<String, bool> saved,

    /// The events whose save runs; another tap on them is dropped.
    @Default(<String>{}) Set<String> savesInProgress,

    /// Whether the failed change was a save (true) or a removal (false).
    @Default(true) bool failedToSave,

    /// Counts failed saves: each shows one Snackbar.
    @Default(0) int saveFailureSerial,
  }) = _PlaceEventsState;
}
