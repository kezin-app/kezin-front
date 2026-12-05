part of 'saved_events_bloc.dart';

@freezed
sealed class SavedEventsEvent with _$SavedEventsEvent {
  /// The tab opened, or "Retry" was tapped.
  const factory SavedEventsEvent.loaded() = SavedEventsLoaded;

  /// The Save toggle of [item] was turned off.
  const factory SavedEventsEvent.unsaved(SavedEvent item) = SavedEventsUnsaved;

  /// "Undo" of the snackbar after the last unsave.
  const factory SavedEventsEvent.undone() = SavedEventsUndone;
}
