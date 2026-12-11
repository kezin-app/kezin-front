import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_schedule.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/apply_event_schedule_change_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'event_schedule_bloc.freezed.dart';
part 'event_schedule_event.dart';
part 'event_schedule_state.dart';

/// The «Когда» sheet (BRQ-04 R2, R18, R19): holds the dates and times while
/// they are typed. Every change goes through the use case, which resolves
/// the year, prefills the end and checks the result.
@injectable
class EventScheduleBloc extends Bloc<EventScheduleEvent, EventScheduleState> {
  EventScheduleBloc(this._apply) : super(const EventScheduleState()) {
    on<_Changed>(_onChanged, transformer: sequential());
  }

  final ApplyEventScheduleChangeUseCase _apply;

  Future<void> _onChanged(
    _Changed event,
    Emitter<EventScheduleState> emit,
  ) async {
    final result = await _apply(
      ApplyEventScheduleChangeParams(
        schedule: state.schedule,
        change: event.change,
      ),
    );
    result.fold(
      (_) {},
      (schedule) => emit(EventScheduleState(schedule: schedule, ready: true)),
    );
  }
}
