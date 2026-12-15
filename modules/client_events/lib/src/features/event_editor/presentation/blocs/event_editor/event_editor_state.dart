part of 'event_editor_bloc.dart';

/// What the editor shows.
enum EventEditorPhase {
  /// Reading what the editor opens with.
  loading,

  /// A Draft is kept on the device: "Continue draft" or "New event" (AC22).
  draftOffer,

  /// The editor.
  editing,

  /// The event to edit or to copy could not be read.
  failed,
}

@freezed
sealed class EventEditorState with _$EventEditorState {
  const factory EventEditorState({
    @Default(EventEditorPhase.loading) EventEditorPhase phase,
    @Default(EventDraft()) EventDraft draft,

    /// What the rules say about [draft].
    @Default(EventDraftReview()) EventDraftReview review,

    /// The Draft kept on the device while it is offered.
    EventDraft? keptDraft,
    @Default(<CatalogCategory>[]) List<CatalogCategory> categories,
    @Default(false) bool categoriesFailed,

    /// The Organizer row: the signed-in user; null when it cannot be read.
    EventOrganizerInfo? author,

    /// Every empty required value shows its error (after Publish or Save).
    @Default(false) bool showAllIssues,

    /// The blocks whose sheet was closed with «Готово»: their empty required
    /// values show their errors.
    @Default(<EventEditorBlock>{}) Set<EventEditorBlock> checkedBlocks,

    /// The place of "Create an event here", kept for "New event".
    DraftLocation? placeLocation,

    /// The Draft kept on the device was just restored (A18).
    @Default(false) bool draftRestored,

    /// The editor opened on a copy of an event (S6).
    @Default(false) bool duplicated,

    /// Photos uploading or refused, not yet part of the Draft.
    @Default(<PhotoUpload>[]) List<PhotoUpload> uploads,

    /// The source whose access is being explained before its first use.
    PhotoSource? photoAccessPrompt,

    /// The device refused the camera or the gallery.
    PhotoSource? photoAccessDenied,

    /// The network is away (A21): publishing waits.
    @Default(false) bool offline,
    @Default(false) bool checkingConnection,

    /// The text matched a stop word (rule P19, S5.2); cleared once the title
    /// or the description changes.
    @Default(false) bool contentProhibited,

    /// The publication in flight or its failure.
    @Default(StateStatus.initial()) StateStatus publishStatus,

    /// Set once the server accepted the event.
    PublishResult? published,

    /// Editing a published event: the values when it opened (to tell what
    /// changed), its city, the people who joined, what Save must confirm,
    /// the save in flight and its answer.
    EventDraft? original,
    String? editCityId,
    EventSaveCheck? saveCheck,
    @Default(StateStatus.initial()) StateStatus saveStatus,
    EventUpdateResult? saved,
    Failure? loadFailure,

    /// A retry after [loadFailure] runs: the error stays on screen and its
    /// Retry button shows its loading state.
    @Default(false) bool retrying,
  }) = _EventEditorState;

  const EventEditorState._();

  /// The issue of [field] the editor shows now, or null. A value that is
  /// merely empty (a restriction just ticked included) stays quiet until
  /// its block or the whole page was checked (A2); every other issue shows
  /// at once.
  EventDraftIssue? issueOf(EventDraftField field) {
    final issue = review.issues[field];
    if (issue == null) return null;
    final quiet =
        issue == EventDraftIssue.required ||
        issue == EventDraftIssue.pointMissing ||
        issue == EventDraftIssue.restrictionEmpty ||
        issue == EventDraftIssue.justificationRequired;
    if (!quiet || showAllIssues) return issue;
    return checkedBlocks.contains(EventEditorBlock.of(field)) ? issue : null;
  }

  /// Whether [block] shows an error.
  bool hasIssue(EventEditorBlock block) =>
      block.fields.any((field) => issueOf(field) != null) ||
      (block == EventEditorBlock.about && contentProhibited);

  /// The blocks in error, in page order.
  List<EventEditorBlock> get blocksInError => [
    for (final block in EventEditorBlock.values)
      if (hasIssue(block)) block,
  ];

  /// The values in error, for «N ошибок на странице». Counted like
  /// «Осталось заполнить» (R20): the date and time are one value, so its
  /// start and end count once.
  int get shownIssueCount {
    final fields = {
      for (final field in EventDraftField.values)
        if (issueOf(field) != null) field,
    };
    if (fields.contains(EventDraftField.startAt)) {
      fields.remove(EventDraftField.endAt);
    }
    return fields.length + (contentProhibited ? 1 : 0);
  }

  bool get isEdit => original != null;
}
