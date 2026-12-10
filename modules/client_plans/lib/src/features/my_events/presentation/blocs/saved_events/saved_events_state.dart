part of 'saved_events_bloc.dart';

@freezed
sealed class SavedEventsState with _$SavedEventsState {
  const factory SavedEventsState({
    @Default(true) bool loading,
    @Default(<SavedEvent>[]) List<SavedEvent> items,

    /// The load failed and there is nothing to show.
    Failure? failure,

    /// A refresh failed while the list was on screen: the list stays and the
    /// view reports it with a snackbar (once per [refreshFailureSerial]).
    Failure? refreshFailure,
    @Default(0) int refreshFailureSerial,

    /// The last unsaved item and its place, for "Undo".
    SavedEvent? removed,
    @Default(0) int removedIndex,

    /// Grows on each unsave: shows the snackbar with "Undo".
    @Default(0) int removedSerial,

    /// An unsave or undo that failed; the list is put back.
    Failure? actionFailure,
    @Default(0) int actionFailureSerial,
  }) = _SavedEventsState;
}
