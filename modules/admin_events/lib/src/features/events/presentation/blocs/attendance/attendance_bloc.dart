import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/domain/usecases/get_event_attendance_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'attendance_event.dart';
part 'attendance_state.dart';

/// The Attendance tab of an event (BRQ-13 S7 step 1, A20, A22).
@injectable
class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  AttendanceBloc(this._getEventAttendanceUseCase)
    : super(const AttendanceState()) {
    on<AttendanceStartedEvent>(_start);
    on<AttendanceRefreshedEvent>((event, emit) => _load(emit));
    on<AttendanceReplacedEvent>(
      (event, emit) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          attendance: event.attendance,
        ),
      ),
    );
  }

  final GetEventAttendanceUseCase _getEventAttendanceUseCase;
  String _eventId = '';

  Future<void> _start(
    AttendanceStartedEvent event,
    Emitter<AttendanceState> emit,
  ) {
    // The tab reads the server once per event; a refresh is its own event.
    if (_eventId == event.eventId && !state.status.isInitial) {
      return Future.value();
    }
    _eventId = event.eventId;
    return _load(emit);
  }

  Future<void> _load(Emitter<AttendanceState> emit) async {
    final previous = state;
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _getEventAttendanceUseCase(_eventId);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(previous.copyWith(status: StateStatus.error(failure))),
      (attendance) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          attendance: attendance,
        ),
      ),
    );
  }
}
