import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/domain/usecases/get_event_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'event_event.dart';
part 'event_state.dart';

/// The staff card of one event (BRQ-13 S3, A1).
@injectable
class EventBloc extends Bloc<EventEvent, EventState> {
  EventBloc(
    this._getEventUseCase, {
    @ignoreParam DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const EventState()) {
    on<EventStartedEvent>(_start);
    on<EventRefreshedEvent>((event, emit) => _load(emit));
  }

  final GetEventUseCase _getEventUseCase;
  final DateTime Function() _now;
  String _eventId = '';

  Future<void> _start(
    EventStartedEvent event,
    Emitter<EventState> emit,
  ) {
    _eventId = event.eventId;
    return _load(emit);
  }

  Future<void> _load(Emitter<EventState> emit) async {
    final previous = state;
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _getEventUseCase(_eventId);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(previous.copyWith(status: StateStatus.error(failure))),
      (event) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          event: event,
          loadedAt: _now(),
        ),
      ),
    );
  }
}
