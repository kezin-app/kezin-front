import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_plans/src/features/my_events/domain/entities/saved_event.dart';
import 'package:client_plans/src/features/my_events/domain/usecases/load_saved_events_use_case.dart';
import 'package:client_plans/src/features/my_events/domain/usecases/set_event_saved_params.dart';
import 'package:client_plans/src/features/my_events/domain/usecases/set_event_saved_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'saved_events_bloc.freezed.dart';
part 'saved_events_event.dart';
part 'saved_events_state.dart';

/// The "Saved" tab of My events (Q-SAVE). Unsaving removes the item at once
/// and keeps it for "Undo"; a failed request puts the list back.
@injectable
class SavedEventsBloc extends Bloc<SavedEventsEvent, SavedEventsState> {
  SavedEventsBloc(this._load, this._setSaved)
    : super(const SavedEventsState()) {
    on<SavedEventsLoaded>(_onLoaded, transformer: restartable());
    on<SavedEventsUnsaved>(_onUnsaved, transformer: sequential());
    on<SavedEventsUndone>(_onUndone, transformer: droppable());
  }

  final LoadSavedEventsUseCase _load;
  final SetEventSavedUseCase _setSaved;

  Future<void> _onLoaded(
    SavedEventsLoaded event,
    Emitter<SavedEventsState> emit,
  ) async {
    // A retry after a failure keeps the error on screen (its Retry button
    // shows the loading state) until the answer replaces it.
    emit(state.copyWith(loading: true));
    final result = await _load(const NoParams());
    result.fold(
      (failure) => emit(
        state.items.isEmpty
            ? state.copyWith(loading: false, failure: failure)
            // A refresh that fails keeps the content on screen.
            : state.copyWith(
                loading: false,
                refreshFailure: failure,
                refreshFailureSerial: state.refreshFailureSerial + 1,
              ),
      ),
      (items) =>
          emit(state.copyWith(loading: false, failure: null, items: items)),
    );
  }

  Future<void> _onUnsaved(
    SavedEventsUnsaved event,
    Emitter<SavedEventsState> emit,
  ) async {
    final index = state.items.indexWhere(
      (item) => item.eventId == event.item.eventId,
    );
    if (index < 0) return;
    final before = state.items;
    emit(
      state.copyWith(
        items: [...before]..removeAt(index),
        removed: event.item,
        removedIndex: index,
        removedSerial: state.removedSerial + 1,
      ),
    );
    final result = await _setSaved(
      SetEventSavedParams(event.item.eventId, saved: false),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          items: _insert(state.items, event.item, index),
          removed: null,
          actionFailure: failure,
          actionFailureSerial: state.actionFailureSerial + 1,
        ),
      ),
      (_) {},
    );
  }

  Future<void> _onUndone(
    SavedEventsUndone event,
    Emitter<SavedEventsState> emit,
  ) async {
    final removed = state.removed;
    if (removed == null) return;
    emit(
      state.copyWith(
        items: _insert(state.items, removed, state.removedIndex),
        removed: null,
      ),
    );
    final result = await _setSaved(
      SetEventSavedParams(removed.eventId, saved: true),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          items: [
            for (final item in state.items)
              if (item.eventId != removed.eventId) item,
          ],
          actionFailure: failure,
          actionFailureSerial: state.actionFailureSerial + 1,
        ),
      ),
      (_) {},
    );
  }

  static List<SavedEvent> _insert(
    List<SavedEvent> items,
    SavedEvent item,
    int index,
  ) {
    if (items.any((other) => other.eventId == item.eventId)) return items;
    return [...items]..insert(index.clamp(0, items.length), item);
  }
}
