import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/discard_event_draft_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/open_event_editor_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/update_event_draft_use_case.dart';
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
    this._open,
    this._update,
    this._discard,
  ) : super(const EventEditorState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_Continued>(_onContinued);
    on<_Restarted>(_onRestarted, transformer: droppable());
    on<_Changed>(_onChanged, transformer: restartable());
    on<_ValidationRequested>(_onValidationRequested);
  }

  /// The signed-in user the Draft belongs to (BRQ-04 R12).
  final String ownerId;

  final OpenEventEditorUseCase _open;
  final UpdateEventDraftUseCase _update;
  final DiscardEventDraftUseCase _discard;

  Future<void> _onStarted(
    _Started event,
    Emitter<EventEditorState> emit,
  ) async {
    emit(const EventEditorState());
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
    final result = await _update(
      UpdateEventDraftParams(ownerId: ownerId, draft: event.draft),
    );
    result.fold((_) {}, (draft) => emit(state.copyWith(draft: draft)));
  }

  void _onValidationRequested(
    _ValidationRequested event,
    Emitter<EventEditorState> emit,
  ) => emit(state.copyWith(showAllIssues: true));
}
