part of 'event_save_bloc.dart';

@freezed
sealed class EventSaveEvent with _$EventSaveEvent {
  /// The page loaded with the viewer's saved state.
  const factory EventSaveEvent.synced({required bool isSaved}) =
      EventSaveSynced;

  /// The Save icon was tapped.
  const factory EventSaveEvent.toggled() = EventSaveToggled;
}
