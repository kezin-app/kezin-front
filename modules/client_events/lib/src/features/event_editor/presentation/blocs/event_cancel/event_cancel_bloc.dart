import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_editor/domain/entities/cancel_reason.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_cancel_result.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/cancel_event_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'event_cancel_bloc.freezed.dart';
part 'event_cancel_event.dart';
part 'event_cancel_state.dart';

/// The cancellation of one own event (BRQ-04 S3): maps the submit to a
/// state and calls one use case; a second tap while one runs is dropped.
@injectable
class EventCancelBloc extends Bloc<EventCancelEvent, EventCancelState> {
  EventCancelBloc(@factoryParam this.eventId, this._cancel)
    : super(const EventCancelState()) {
    on<_Submitted>(_onSubmitted, transformer: droppable());
  }

  final String eventId;
  final CancelEventUseCase _cancel;

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<EventCancelState> emit,
  ) async {
    emit(const EventCancelState(status: StateStatus.loading()));
    final result = await _cancel(
      CancelEventParams(
        eventId: eventId,
        reason: event.reason,
        text: event.text,
      ),
    );
    result.fold(
      (failure) => emit(EventCancelState(status: StateStatus.error(failure))),
      (done) => emit(
        EventCancelState(status: const StateStatus.success(), result: done),
      ),
    );
  }
}
