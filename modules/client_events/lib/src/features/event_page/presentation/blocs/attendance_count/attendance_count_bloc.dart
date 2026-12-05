import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_attendance_count_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'attendance_count_bloc.freezed.dart';
part 'attendance_count_event.dart';
part 'attendance_count_state.dart';

/// The Organizer's «N из M» of one event (BRQ-06 S2 step 2, AC15): maps the
/// load to a state and calls one use case. A failure shows no counters.
@injectable
class AttendanceCountBloc
    extends Bloc<AttendanceCountEvent, AttendanceCountState> {
  AttendanceCountBloc(@factoryParam this.eventId, this._get)
    : super(const AttendanceCountState()) {
    on<AttendanceCountStarted>(_onStarted, transformer: droppable());
  }

  final String eventId;
  final GetAttendanceCountUseCase _get;

  Future<void> _onStarted(
    AttendanceCountStarted event,
    Emitter<AttendanceCountState> emit,
  ) async {
    final result = await _get(EventIdParams(eventId));
    result.fold(
      (_) {},
      (count) => emit(AttendanceCountState(count: count)),
    );
  }
}
