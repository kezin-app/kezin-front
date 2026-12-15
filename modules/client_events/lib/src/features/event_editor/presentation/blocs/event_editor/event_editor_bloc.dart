import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_organizer_info.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_review.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_save_check.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_update_result.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_source.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_upload.dart';
import 'package:client_events/src/features/event_editor/domain/entities/publish_result.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_capacity_below_participants_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_content_prohibited_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_draft_invalid_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_access_denied_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_refused_failure.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/change_event_draft_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/check_event_editor_connection_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/check_event_save_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/list_event_categories_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/open_event_editor_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/pick_event_photos_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/publish_event_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/restart_event_draft_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/update_event_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/upload_event_photo_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'event_editor_bloc.freezed.dart';
part 'event_editor_event.dart';
part 'event_editor_state.dart';

/// The event editor (BRQ-04 S1, S2, S6): maps events to states and calls one
/// use case per event. Every change is shown at once and, for a new event,
/// kept on the device after it (the latest change wins).
@injectable
class EventEditorBloc extends Bloc<EventEditorEvent, EventEditorState> {
  EventEditorBloc(
    @factoryParam this.ownerId,
    @factoryParam this.editEventId,
    this._open,
    this._change,
    this._restart,
    this._pickPhotos,
    this._uploadPhoto,
    this._publish,
    this._checkSave,
    this._updateEvent,
    this._checkConnection,
    this._listCategories,
  ) : super(const EventEditorState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_Continued>(_onContinued);
    on<_Restarted>(_onRestarted, transformer: droppable());
    on<_Changed>(_onChanged, transformer: restartable());
    on<_BlockChecked>(_onBlockChecked);
    on<_PhotosRequested>(_onPhotosRequested, transformer: droppable());
    on<_PhotoAccessPromptClosed>(_onPhotoAccessPromptClosed);
    on<_PhotoPicked>(_onPhotoPicked, transformer: concurrent());
    on<_UploadRetried>(_onUploadRetried);
    on<_UploadRemoved>(_onUploadRemoved);
    on<_PhotoAccessNoticeClosed>(_onPhotoAccessNoticeClosed);
    on<_PublishRequested>(_onPublishRequested, transformer: droppable());
    on<_SaveRequested>(_onSaveRequested, transformer: droppable());
    on<_SaveConfirmed>(_onSaveConfirmed, transformer: droppable());
    on<_SaveDismissed>(_onSaveDismissed);
    on<_ConnectionRetried>(_onConnectionRetried, transformer: droppable());
    on<_LanguageChanged>(_onLanguageChanged, transformer: restartable());
  }

  /// The signed-in user the Draft belongs to (BRQ-04 R12).
  final String ownerId;

  /// The published event being edited (BRQ-04 S2); null for a new event.
  /// An edit never touches the Draft on the device.
  final String? editEventId;

  final OpenEventEditorUseCase _open;
  final ChangeEventDraftUseCase _change;
  final RestartEventDraftUseCase _restart;
  final PickEventPhotosUseCase _pickPhotos;
  final UploadEventPhotoUseCase _uploadPhoto;
  final PublishEventUseCase _publish;
  final CheckEventSaveUseCase _checkSave;
  final UpdateEventUseCase _updateEvent;
  final CheckEventEditorConnectionUseCase _checkConnection;
  final ListEventCategoriesUseCase _listCategories;
  int _uploadCounter = 0;

  Future<void> _onStarted(
    _Started event,
    Emitter<EventEditorState> emit,
  ) async {
    emit(
      state.phase == EventEditorPhase.failed
          ? state.copyWith(retrying: true)
          : const EventEditorState(),
    );
    final result = await _open(
      OpenEventEditorParams(
        ownerId: ownerId,
        languageCode: event.languageCode,
        placeId: event.placeId,
        editEventId: editEventId,
        duplicateOf: event.duplicateOf,
      ),
    );
    result.fold(
      (failure) => emit(
        EventEditorState(phase: EventEditorPhase.failed, loadFailure: failure),
      ),
      (start) => emit(
        EventEditorState(
          phase: start.keptDraft == null
              ? EventEditorPhase.editing
              : EventEditorPhase.draftOffer,
          draft: start.draft,
          review: start.review,
          keptDraft: start.keptDraft,
          categories: start.categories,
          categoriesFailed: start.categoriesFailed,
          author: start.author,
          placeLocation: start.draft.location,
          offline: start.offline,
          duplicated: event.duplicateOf != null,
          original: editEventId == null ? null : start.draft,
          editCityId: start.cityId,
        ),
      ),
    );
  }

  /// "Continue draft": the kept Draft opens and goes through the rules like
  /// any change.
  void _onContinued(_Continued event, Emitter<EventEditorState> emit) {
    final kept = state.keptDraft;
    if (kept == null) return;
    emit(
      state.copyWith(
        phase: EventEditorPhase.editing,
        draft: kept,
        keptDraft: null,
        draftRestored: true,
      ),
    );
    add(EventEditorEvent.changed(kept));
  }

  Future<void> _onRestarted(
    _Restarted event,
    Emitter<EventEditorState> emit,
  ) async {
    final result = await _restart(
      RestartEventDraftParams(
        ownerId: ownerId,
        languageCode: event.languageCode,
        location: state.placeLocation,
      ),
    );
    result.fold(
      (_) {},
      (fresh) => emit(
        state.copyWith(
          phase: EventEditorPhase.editing,
          draft: fresh.draft,
          review: fresh.review,
          keptDraft: null,
          draftRestored: false,
          duplicated: false,
          showAllIssues: false,
          checkedBlocks: const {},
          uploads: const [],
          contentProhibited: false,
          publishStatus: const StateStatus.initial(),
        ),
      ),
    );
  }

  Future<void> _onChanged(
    _Changed event,
    Emitter<EventEditorState> emit,
  ) async {
    final before = state.draft;
    final textChanged =
        before.title != event.draft.title ||
        before.description != event.draft.description;
    emit(
      state.copyWith(
        draft: event.draft,
        contentProhibited: state.contentProhibited && !textChanged,
      ),
    );
    final result = await _change(
      ChangeEventDraftParams(
        ownerId: ownerId,
        draft: event.draft,
        original: state.original,
        joinedCount: state.review.joinedCount,
      ),
    );
    result.fold(
      (_) {},
      (changed) =>
          emit(state.copyWith(draft: changed.draft, review: changed.review)),
    );
  }

  void _onBlockChecked(_BlockChecked event, Emitter<EventEditorState> emit) =>
      emit(
        state.copyWith(checkedBlocks: {...state.checkedBlocks, event.block}),
      );

  /// Opens the camera or the device picker for the places still free
  /// (BRQ-04 R7).
  Future<void> _onPhotosRequested(
    _PhotosRequested event,
    Emitter<EventEditorState> emit,
  ) async {
    final result = await _pickPhotos(
      PickEventPhotosParams(
        source: event.source,
        taken: state.draft.photos.length + state.uploads.length,
        explained: event.explained,
      ),
    );
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            photoAccessPrompt: null,
            photoAccessDenied: failure is EventPhotoAccessDeniedFailure
                ? failure.photoSource
                : state.photoAccessDenied,
          ),
        );
      },
      (pick) {
        emit(
          state.copyWith(
            photoAccessDenied: null,
            photoAccessPrompt: pick.needsExplanation ? event.source : null,
          ),
        );
        for (final file in pick.files) {
          add(EventEditorEvent.photoPicked(file));
        }
      },
    );
  }

  void _onPhotoAccessPromptClosed(
    _PhotoAccessPromptClosed event,
    Emitter<EventEditorState> emit,
  ) => emit(state.copyWith(photoAccessPrompt: null));

  /// Uploads one photo; it joins the Draft when accepted, or stays in the
  /// list with its reason (A17).
  Future<void> _onPhotoPicked(
    _PhotoPicked event,
    Emitter<EventEditorState> emit,
  ) async {
    final upload = PhotoUpload(
      localId: '${_uploadCounter++}',
      file: event.file,
    );
    emit(state.copyWith(uploads: [...state.uploads, upload]));
    final result = await _uploadPhoto(event.file);
    // Removed while it was on its way: the answer is dropped.
    if (!state.uploads.any((item) => item.localId == upload.localId)) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          offline: state.offline || failure is NoConnectionFailure,
          uploads: [
            for (final item in state.uploads)
              if (item.localId == upload.localId)
                PhotoUpload(
                  localId: item.localId,
                  file: item.file,
                  refusal: failure is EventPhotoRefusedFailure
                      ? failure.reason
                      : PhotoRefusal.failed,
                )
              else
                item,
          ],
        ),
      ),
      (photo) {
        emit(
          state.copyWith(
            uploads: [
              for (final item in state.uploads)
                if (item.localId != upload.localId) item,
            ],
          ),
        );
        add(
          EventEditorEvent.changed(
            state.draft.copyWith(photos: [...state.draft.photos, photo]),
          ),
        );
      },
    );
  }

  /// "Retry": the refused row leaves and its file is uploaded again.
  void _onUploadRetried(_UploadRetried event, Emitter<EventEditorState> emit) {
    final upload = state.uploads
        .where((item) => item.localId == event.localId)
        .firstOrNull;
    if (upload == null) return;
    emit(
      state.copyWith(
        uploads: [
          for (final item in state.uploads)
            if (item.localId != event.localId) item,
        ],
      ),
    );
    add(EventEditorEvent.photoPicked(upload.file));
  }

  void _onUploadRemoved(_UploadRemoved event, Emitter<EventEditorState> emit) =>
      emit(
        state.copyWith(
          uploads: [
            for (final item in state.uploads)
              if (item.localId != event.localId) item,
          ],
        ),
      );

  void _onPhotoAccessNoticeClosed(
    _PhotoAccessNoticeClosed event,
    Emitter<EventEditorState> emit,
  ) => emit(state.copyWith(photoAccessDenied: null));

  /// Publish (BRQ-04 S1.4): every value is checked and shows its error, then
  /// the use case runs the checks and the publication. A second tap while
  /// one runs is dropped.
  Future<void> _onPublishRequested(
    _PublishRequested event,
    Emitter<EventEditorState> emit,
  ) async {
    emit(
      state.copyWith(
        showAllIssues: true,
        publishStatus: const StateStatus.loading(),
      ),
    );
    final result = await _publish(
      PublishEventParams(
        ownerId: ownerId,
        draft: state.draft,
        languageCode: event.languageCode,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          publishStatus: StateStatus.error(failure),
          offline: state.offline || failure is NoConnectionFailure,
          contentProhibited:
              state.contentProhibited ||
              failure is EventContentProhibitedFailure,
          review: failure is EventDraftInvalidFailure
              ? _withIssues(failure)
              : state.review,
        ),
      ),
      (published) => emit(
        state.copyWith(
          publishStatus: const StateStatus.success(),
          published: published,
          offline: false,
        ),
      ),
    );
  }

  /// Save on an edited event (BRQ-04 S2): the use case checks it and says
  /// what the Organizer must confirm first (R8, A8).
  Future<void> _onSaveRequested(
    _SaveRequested event,
    Emitter<EventEditorState> emit,
  ) async {
    final original = state.original;
    if (original == null) return;
    emit(state.copyWith(showAllIssues: true, saveCheck: null));
    final result = await _checkSave(
      CheckEventSaveParams(
        draft: state.draft,
        original: original,
        joinedCount: state.review.joinedCount,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          saveStatus: StateStatus.error(failure),
          review: failure is EventDraftInvalidFailure
              ? _withIssues(failure)
              : state.review,
        ),
      ),
      (check) => emit(
        state.copyWith(
          saveCheck: check,
          saveStatus: const StateStatus.initial(),
        ),
      ),
    );
  }

  Future<void> _onSaveConfirmed(
    _SaveConfirmed event,
    Emitter<EventEditorState> emit,
  ) async {
    final eventId = editEventId;
    if (eventId == null) return;
    emit(
      state.copyWith(
        saveCheck: null,
        saveStatus: const StateStatus.loading(),
      ),
    );
    final result = await _updateEvent(
      UpdateEventParams(
        eventId: eventId,
        draft: state.draft,
        cityId: state.editCityId,
        joinedCount: state.review.joinedCount,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          saveStatus: StateStatus.error(failure),
          offline: state.offline || failure is NoConnectionFailure,
          contentProhibited:
              state.contentProhibited ||
              failure is EventContentProhibitedFailure,
          review: switch (failure) {
            EventDraftInvalidFailure() => _withIssues(failure),
            EventCapacityBelowParticipantsFailure(:final joinedCount?) =>
              _withJoined(joinedCount),
            _ => state.review,
          },
        ),
      ),
      (saved) => emit(
        state.copyWith(
          saveStatus: const StateStatus.success(),
          saved: saved,
          original: state.draft,
          offline: false,
        ),
      ),
    );
  }

  void _onSaveDismissed(_SaveDismissed event, Emitter<EventEditorState> emit) =>
      emit(state.copyWith(saveCheck: null));

  /// "Retry" on the offline banner (A21): an answer brings publishing back.
  Future<void> _onConnectionRetried(
    _ConnectionRetried event,
    Emitter<EventEditorState> emit,
  ) async {
    emit(state.copyWith(checkingConnection: true));
    final result = await _checkConnection(event.languageCode);
    result.fold(
      (failure) => emit(
        state.copyWith(
          checkingConnection: false,
          offline: failure is NoConnectionFailure,
        ),
      ),
      (categories) => emit(
        state.copyWith(
          checkingConnection: false,
          offline: false,
          categories: categories,
          categoriesFailed: false,
          publishStatus: const StateStatus.initial(),
          saveStatus: const StateStatus.initial(),
        ),
      ),
    );
  }

  /// A failure keeps the names already shown.
  Future<void> _onLanguageChanged(
    _LanguageChanged event,
    Emitter<EventEditorState> emit,
  ) async {
    final result = await _listCategories(event.languageCode);
    result.fold(
      (_) {},
      (categories) => emit(
        state.copyWith(categories: categories, categoriesFailed: false),
      ),
    );
  }

  /// The review once more people joined than the editor knew of: the sheet
  /// and the block say so (A9).
  EventDraftReview _withJoined(int joinedCount) => EventDraftReview(
    issues: {
      ...state.review.issues,
      EventDraftField.capacity: EventDraftIssue.capacityBelowJoined,
    },
    emptyRequired: state.review.emptyRequired,
    needsModeratorReview: state.review.needsModeratorReview,
    startsWithinHour: state.review.startsWithinHour,
    restrictionLocked: state.review.restrictionLocked,
    joinedCount: joinedCount,
  );

  /// The review with the issues the use case found at its own instant (a
  /// start that has passed since the last change, for example).
  EventDraftReview _withIssues(EventDraftInvalidFailure failure) =>
      EventDraftReview(
        issues: failure.issues,
        emptyRequired: state.review.emptyRequired,
        needsModeratorReview: state.review.needsModeratorReview,
        startsWithinHour: state.review.startsWithinHour,
        restrictionLocked: state.review.restrictionLocked,
        joinedCount: state.review.joinedCount,
      );
}
