part of 'event_editor_bloc.dart';

/// What the form shows.
enum EventEditorPhase {
  /// Reading the kept Draft.
  loading,

  /// A Draft exists: "Continue draft" or "New event" (AC22).
  choice,

  /// The form.
  editing,

  /// The event to edit could not be read.
  failed,
}

@freezed
sealed class EventEditorState with _$EventEditorState {
  const factory EventEditorState({
    @Default(EventEditorPhase.loading) EventEditorPhase phase,
    @Default(EventDraft()) EventDraft draft,
    @Default(<CatalogCategory>[]) List<CatalogCategory> categories,
    @Default(false) bool categoriesFailed,

    /// Empty required fields show their errors too (after Publish).
    @Default(false) bool showAllIssues,

    /// The place of "Create an event here", set on an empty form and on "New
    /// event".
    DraftLocation? placeLocation,

    /// Photos uploading or refused, not yet part of the Draft.
    @Default(<PhotoUpload>[]) List<PhotoUpload> uploads,

    /// The publication in flight or its failure.
    @Default(StateStatus.initial()) StateStatus publishStatus,

    /// Set once the server accepted the event.
    PublishResult? published,

    /// Editing a published event: the values when it opened (to tell what
    /// changed), its city, the save in flight and its answer, or the load
    /// failure.
    EventDraft? original,
    String? editCityId,
    @Default(StateStatus.initial()) StateStatus saveStatus,
    EventUpdateResult? saved,
    Failure? loadFailure,

    /// A retry after [loadFailure] runs: the error stays on screen and its
    /// Retry button shows its loading state.
    @Default(false) bool retrying,
  }) = _EventEditorState;
}
