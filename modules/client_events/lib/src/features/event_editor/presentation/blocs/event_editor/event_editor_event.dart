part of 'event_editor_bloc.dart';

@freezed
sealed class EventEditorEvent with _$EventEditorEvent {
  /// Opens the editor: a new event, the event to edit or a copy.
  const factory EventEditorEvent.started({
    required String languageCode,

    /// The catalog place of "Create an event here".
    String? placeId,

    /// Opens a copy of this own event as the new Draft (S6).
    String? duplicateOf,
  }) = _Started;

  /// "Continue draft" (AC22).
  const factory EventEditorEvent.continued() = _Continued;

  /// "New event" and the confirmed "Start over": deletes the kept Draft.
  const factory EventEditorEvent.restarted({required String languageCode}) =
      _Restarted;

  /// The Organizer changed a value.
  const factory EventEditorEvent.changed(EventDraft draft) = _Changed;

  /// «Готово» in the sheet of a block: its empty required values show
  /// their errors too (A2).
  const factory EventEditorEvent.blockChecked(EventEditorBlock block) =
      _BlockChecked;

  /// "Take a photo" or "Choose from the gallery"; [explained] once the
  /// Organizer allowed the access in the explanation.
  const factory EventEditorEvent.photosRequested(
    PhotoSource source, {
    @Default(false) bool explained,
  }) = _PhotosRequested;

  /// "Not now" in the explanation of an access.
  const factory EventEditorEvent.photoAccessPromptClosed() =
      _PhotoAccessPromptClosed;

  /// One picked file to check and upload.
  const factory EventEditorEvent.photoPicked(AppPickedFile file) = _PhotoPicked;

  /// "Retry" on a photo that did not upload.
  const factory EventEditorEvent.uploadRetried(String localId) = _UploadRetried;

  /// Removes an uploading or refused photo from the list.
  const factory EventEditorEvent.uploadRemoved(String localId) = _UploadRemoved;

  /// The notice of a refused camera or gallery was closed.
  const factory EventEditorEvent.photoAccessNoticeClosed() =
      _PhotoAccessNoticeClosed;

  /// Publish: checks every value, the acknowledgments, then publishes.
  const factory EventEditorEvent.publishRequested({
    required String languageCode,
  }) = _PublishRequested;

  /// Save on an edited event: checks it and says what must be confirmed.
  const factory EventEditorEvent.saveRequested() = _SaveRequested;

  /// The Organizer confirmed the save (or nothing needed confirming).
  const factory EventEditorEvent.saveConfirmed() = _SaveConfirmed;

  /// The Organizer closed a confirmation without saving.
  const factory EventEditorEvent.saveDismissed() = _SaveDismissed;

  /// The interface language changed (BRQ-14 AC2): the categories load again,
  /// named in [languageCode]; the Draft stays as it is.
  const factory EventEditorEvent.languageChanged({
    required String languageCode,
  }) = _LanguageChanged;

  /// "Retry" on the offline banner.
  const factory EventEditorEvent.connectionRetried({
    required String languageCode,
  }) = _ConnectionRetried;
}
