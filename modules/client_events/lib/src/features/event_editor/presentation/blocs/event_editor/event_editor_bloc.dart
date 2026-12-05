import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_update_result.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_upload.dart';
import 'package:client_events/src/features/event_editor/domain/entities/publish_result.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_refused_failure.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/discard_event_draft_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/duplicate_event_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/load_event_for_edit_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/open_event_editor_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/pick_event_photos_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/publish_event_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/update_event_draft_use_case.dart';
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

/// The event form (BRQ-04 S1): maps events to states and calls one use case
/// per event. Every change is shown at once and kept on the device after it
/// (the latest change wins).
@injectable
class EventEditorBloc extends Bloc<EventEditorEvent, EventEditorState> {
  EventEditorBloc(
    @factoryParam this.ownerId,
    @factoryParam this.editEventId,
    this._open,
    this._update,
    this._discard,
    this._pickPhotos,
    this._uploadPhoto,
    this._publish,
    this._loadForEdit,
    this._updateEvent,
    this._duplicate,
  ) : super(const EventEditorState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_Continued>(_onContinued);
    on<_Restarted>(_onRestarted, transformer: droppable());
    on<_Changed>(_onChanged, transformer: restartable());
    on<_ValidationRequested>(_onValidationRequested);
    on<_PhotosRequested>(_onPhotosRequested, transformer: droppable());
    on<_PhotoPicked>(_onPhotoPicked, transformer: concurrent());
    on<_UploadDismissed>(_onUploadDismissed);
    on<_PublishRequested>(_onPublishRequested, transformer: droppable());
    on<_SaveRequested>(_onSaveRequested, transformer: droppable());
  }

  /// The signed-in user the Draft belongs to (BRQ-04 R12).
  final String ownerId;

  /// The published event being edited (BRQ-04 S2); null for a new event.
  /// An edit never touches the Draft on the device.
  final String? editEventId;

  final OpenEventEditorUseCase _open;
  final UpdateEventDraftUseCase _update;
  final DiscardEventDraftUseCase _discard;
  final PickEventPhotosUseCase _pickPhotos;
  final UploadEventPhotoUseCase _uploadPhoto;
  final PublishEventUseCase _publish;
  final LoadEventForEditUseCase _loadForEdit;
  final UpdateEventUseCase _updateEvent;
  final DuplicateEventUseCase _duplicate;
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
    final copyOf = event.duplicateOf;
    if (copyOf != null) {
      await _startDuplicate(copyOf, event.languageCode, emit);
      return;
    }
    final editId = editEventId;
    if (editId != null) {
      await _startEdit(editId, event.languageCode, emit);
      return;
    }
    final result = await _open(
      OpenEventEditorParams(
        ownerId: ownerId,
        languageCode: event.languageCode,
        placeId: event.placeId,
      ),
    );
    result.fold(
      // The use case does not fail; an open form without a Draft is the
      // safe answer if it ever does.
      (_) => emit(const EventEditorState(phase: EventEditorPhase.editing)),
      (start) {
        final draft = start.draft;
        emit(
          EventEditorState(
            phase: draft == null
                ? EventEditorPhase.editing
                : EventEditorPhase.choice,
            draft: draft ?? EventDraft(location: start.placeLocation),
            placeLocation: start.placeLocation,
            categories: start.categories,
            categoriesFailed: start.categoriesFailed,
          ),
        );
      },
    );
  }

  void _onContinued(_Continued event, Emitter<EventEditorState> emit) =>
      emit(state.copyWith(phase: EventEditorPhase.editing));

  Future<void> _onRestarted(
    _Restarted event,
    Emitter<EventEditorState> emit,
  ) async {
    await _discard(ownerId);
    emit(
      state.copyWith(
        phase: EventEditorPhase.editing,
        draft: EventDraft(location: state.placeLocation),
        showAllIssues: false,
      ),
    );
  }

  Future<void> _onChanged(
    _Changed event,
    Emitter<EventEditorState> emit,
  ) async {
    emit(state.copyWith(draft: event.draft));
    if (editEventId != null) return;
    final result = await _update(
      UpdateEventDraftParams(ownerId: ownerId, draft: event.draft),
    );
    result.fold((_) {}, (draft) => emit(state.copyWith(draft: draft)));
  }

  void _onValidationRequested(
    _ValidationRequested event,
    Emitter<EventEditorState> emit,
  ) => emit(state.copyWith(showAllIssues: true));

  /// Opens the device picker for the places still free (BRQ-04 R7).
  Future<void> _onPhotosRequested(
    _PhotosRequested event,
    Emitter<EventEditorState> emit,
  ) async {
    final free =
        EventDraftRules.photoMax -
        state.draft.photos.length -
        state.uploads.length;
    final result = await _pickPhotos(free);
    result.fold((_) {}, (files) {
      for (final file in files.take(free)) {
        add(EventEditorEvent.photoPicked(file));
      }
    });
  }

  /// Uploads one photo; it joins the Draft when accepted, or stays in the
  /// list with its reason (A17).
  Future<void> _onPhotoPicked(
    _PhotoPicked event,
    Emitter<EventEditorState> emit,
  ) async {
    final upload = PhotoUpload(
      localId: '${_uploadCounter++}',
      filename: event.file.filename,
    );
    emit(state.copyWith(uploads: [...state.uploads, upload]));
    final result = await _uploadPhoto(event.file);
    result.fold(
      (failure) => emit(
        state.copyWith(
          uploads: [
            for (final item in state.uploads)
              if (item.localId == upload.localId)
                PhotoUpload(
                  localId: item.localId,
                  filename: item.filename,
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

  void _onUploadDismissed(
    _UploadDismissed event,
    Emitter<EventEditorState> emit,
  ) => emit(
    state.copyWith(
      uploads: [
        for (final item in state.uploads)
          if (item.localId != event.localId) item,
      ],
    ),
  );

  /// Publish (BRQ-04 S1.4): every field is checked and shows its error, then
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
      (failure) =>
          emit(state.copyWith(publishStatus: StateStatus.error(failure))),
      (published) => emit(
        state.copyWith(
          publishStatus: const StateStatus.success(),
          published: published,
        ),
      ),
    );
  }

  Future<void> _startEdit(
    String eventId,
    String languageCode,
    Emitter<EventEditorState> emit,
  ) async {
    final result = await _loadForEdit(
      LoadEventForEditParams(eventId: eventId, languageCode: languageCode),
    );
    result.fold(
      (failure) => emit(
        EventEditorState(
          phase: EventEditorPhase.failed,
          loadFailure: failure,
        ),
      ),
      (start) => emit(
        EventEditorState(
          phase: EventEditorPhase.editing,
          draft: start.snapshot.draft,
          original: start.snapshot.draft,
          editCityId: start.snapshot.cityId,
          categories: start.categories,
          categoriesFailed: start.categoriesFailed,
        ),
      ),
    );
  }

  /// Save an edited event (BRQ-04 S2): every field is checked and shows its
  /// error, then the use case saves.
  Future<void> _onSaveRequested(
    _SaveRequested event,
    Emitter<EventEditorState> emit,
  ) async {
    final eventId = editEventId;
    if (eventId == null) return;
    emit(
      state.copyWith(
        showAllIssues: true,
        saveStatus: const StateStatus.loading(),
      ),
    );
    final result = await _updateEvent(
      UpdateEventParams(
        eventId: eventId,
        draft: state.draft,
        cityId: state.editCityId,
      ),
    );
    result.fold(
      (failure) => emit(state.copyWith(saveStatus: StateStatus.error(failure))),
      (saved) => emit(
        state.copyWith(
          saveStatus: const StateStatus.success(),
          saved: saved,
          original: state.draft,
        ),
      ),
    );
  }

  /// A copy of an own event opens as the new Draft (BRQ-04 S6): no values
  /// are kept apart from the Draft on the device, the dates are empty.
  Future<void> _startDuplicate(
    String eventId,
    String languageCode,
    Emitter<EventEditorState> emit,
  ) async {
    final result = await _duplicate(
      DuplicateEventParams(
        ownerId: ownerId,
        eventId: eventId,
        languageCode: languageCode,
      ),
    );
    result.fold(
      (failure) => emit(
        EventEditorState(phase: EventEditorPhase.failed, loadFailure: failure),
      ),
      (start) => emit(
        EventEditorState(
          phase: EventEditorPhase.editing,
          draft: start.snapshot.draft,
          categories: start.categories,
          categoriesFailed: start.categoriesFailed,
        ),
      ),
    );
  }
}
