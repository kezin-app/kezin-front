part of 'event_editor_bloc.dart';

@freezed
sealed class EventEditorEvent with _$EventEditorEvent {
  /// Opens the form: reads the kept Draft and the categories.
  const factory EventEditorEvent.started({
    required String languageCode,
    String? placeId,
  }) = _Started;

  /// "Continue draft".
  const factory EventEditorEvent.continued() = _Continued;

  /// "New event": forgets the kept Draft.
  const factory EventEditorEvent.restarted() = _Restarted;

  /// The Organizer changed a field.
  const factory EventEditorEvent.changed(EventDraft draft) = _Changed;

  /// Publish asked for the whole form to be checked (Story 105.4): empty
  /// required fields show their errors too.
  const factory EventEditorEvent.validationRequested() = _ValidationRequested;
}
