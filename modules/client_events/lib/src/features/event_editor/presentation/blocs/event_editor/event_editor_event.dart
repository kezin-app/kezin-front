part of 'event_editor_bloc.dart';

@freezed
sealed class EventEditorEvent with _$EventEditorEvent {
  /// Opens the form: reads the kept Draft and the categories.
  const factory EventEditorEvent.started({
    required String languageCode,
    String? placeId,

    /// Opens a copy of this own event as the new Draft (Story 105.7).
    String? duplicateOf,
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

  /// "Add photos": opens the device picker.
  const factory EventEditorEvent.photosRequested() = _PhotosRequested;

  /// One picked file to check and upload.
  const factory EventEditorEvent.photoPicked(AppPickedFile file) = _PhotoPicked;

  /// Removes a refused photo's reason from the list.
  const factory EventEditorEvent.uploadDismissed(String localId) =
      _UploadDismissed;

  /// Publish: checks every field, the acknowledgments, then publishes.
  const factory EventEditorEvent.publishRequested({
    required String languageCode,
  }) = _PublishRequested;

  /// Save an edited event.
  const factory EventEditorEvent.saveRequested() = _SaveRequested;
}
