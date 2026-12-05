import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/usecases/add_event_to_calendar_params.dart';
import 'package:client_events/src/features/event_page/domain/usecases/add_event_to_calendar_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'event_calendar_bloc.freezed.dart';
part 'event_calendar_event.dart';
part 'event_calendar_state.dart';

/// "Add to calendar" of the event page (BRQ-08 S3, A8): maps the tap to one
/// use case and reports whether the entry was saved.
@injectable
class EventCalendarBloc extends Bloc<EventCalendarEvent, EventCalendarState> {
  EventCalendarBloc(this._add) : super(const EventCalendarState()) {
    on<EventCalendarPressed>(_onPressed, transformer: droppable());
  }

  final AddEventToCalendarUseCase _add;

  Future<void> _onPressed(
    EventCalendarPressed event,
    Emitter<EventCalendarState> emit,
  ) async {
    emit(state.copyWith(running: true));
    final result = await _add(
      AddEventToCalendarParams(
        event: event.event,
        languageCode: event.languageCode,
      ),
    );
    final added = result.fold((_) => false, (added) => added);
    emit(
      state.copyWith(
        running: false,
        added: added,
        outcomeSerial: state.outcomeSerial + 1,
      ),
    );
  }
}
