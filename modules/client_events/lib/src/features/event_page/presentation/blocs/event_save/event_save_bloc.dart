import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_page/domain/usecases/set_event_saved_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'event_save_bloc.freezed.dart';
part 'event_save_event.dart';
part 'event_save_state.dart';

/// The Save icon of the event page (BRQ-03 S1.4, A5; Q-SAVE). The icon flips
/// at once; a failure reverts it and is reported once. A tap while a save runs
/// is dropped.
@injectable
class EventSaveBloc extends Bloc<EventSaveEvent, EventSaveState> {
  EventSaveBloc(@factoryParam this.eventId, this._setSaved)
    : super(const EventSaveState()) {
    on<EventSaveSynced>(
      (event, emit) {
        if (state.busy) return;
        emit(state.copyWith(isSaved: event.isSaved));
      },
    );
    on<EventSaveToggled>(_onToggle, transformer: droppable());
  }

  final String eventId;
  final SetEventSavedUseCase _setSaved;

  Future<void> _onToggle(
    EventSaveToggled event,
    Emitter<EventSaveState> emit,
  ) async {
    final wanted = !state.isSaved;
    emit(state.copyWith(isSaved: wanted, busy: true));
    final result = await _setSaved(SetEventSavedParams(eventId, saved: wanted));
    result.fold(
      (failure) => emit(
        state.copyWith(
          isSaved: !wanted,
          busy: false,
          failure: failure,
          failureSerial: state.failureSerial + 1,
        ),
      ),
      (saved) => emit(state.copyWith(isSaved: saved, busy: false)),
    );
  }
}
