import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_event.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/list_place_events_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/set_place_event_saved_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'place_events_bloc.freezed.dart';
part 'place_events_event.dart';
part 'place_events_state.dart';

/// The upcoming events of the place page (BRQ-04 R24) and their Save
/// toggles. A list that fails stays empty, so the page shows no section; a
/// next page that fails can be asked for again. A toggle flips at once; a
/// failure reverts it and is reported once.
@injectable
class PlaceEventsBloc extends Bloc<PlaceEventsEvent, PlaceEventsState> {
  PlaceEventsBloc(@factoryParam this.placeId, this._listEvents, this._setSaved)
    : super(const PlaceEventsState()) {
    on<PlaceEventsRequested>(_onRequested, transformer: droppable());
    on<PlaceEventsSaveToggled>(_onSaveToggled);
  }

  final String placeId;
  final ListPlaceEventsUseCase _listEvents;
  final SetPlaceEventSavedUseCase _setSaved;

  Future<void> _onRequested(
    PlaceEventsRequested event,
    Emitter<PlaceEventsState> emit,
  ) async {
    if (!state.hasNext) return;
    final result = await _listEvents(
      ListPlaceEventsParams(placeId, page: state.page + 1),
    );
    result.fold((_) {}, (page) {
      // A page that repeats a card (the list moved) adds it only once.
      final known = {for (final item in state.events) item.eventId};
      emit(
        state.copyWith(
          events: [
            ...state.events,
            for (final item in page.events)
              if (!known.contains(item.eventId)) item,
          ],
          page: page.page,
          hasNext: page.hasNext,
          total: page.total,
        ),
      );
    });
  }

  Future<void> _onSaveToggled(
    PlaceEventsSaveToggled event,
    Emitter<PlaceEventsState> emit,
  ) async {
    final id = event.eventId;
    if (state.savesInProgress.contains(id)) return;
    emit(
      state.copyWith(
        saved: {...state.saved, id: event.saved},
        savesInProgress: {...state.savesInProgress, id},
      ),
    );
    final result = await _setSaved(
      SetPlaceEventSavedParams(id, saved: event.saved),
    );
    final running = {...state.savesInProgress}..remove(id);
    result.fold(
      (_) => emit(
        state.copyWith(
          saved: {...state.saved, id: !event.saved},
          savesInProgress: running,
          failedToSave: event.saved,
          saveFailureSerial: state.saveFailureSerial + 1,
        ),
      ),
      (isSaved) => emit(
        state.copyWith(
          saved: {...state.saved, id: isSaved},
          savesInProgress: running,
        ),
      ),
    );
  }
}
