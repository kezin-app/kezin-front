import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/domain/usecases/create_attendance_correction_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'attendance_correction_event.dart';
part 'attendance_correction_state.dart';

/// Saves one correction of an Attendance Record (BRQ-13 S7 steps 2-3).
@injectable
class AttendanceCorrectionBloc
    extends Bloc<AttendanceCorrectionEvent, AttendanceCorrectionState> {
  AttendanceCorrectionBloc(this._createAttendanceCorrectionUseCase)
    : super(const AttendanceCorrectionState()) {
    on<AttendanceCorrectionSubmittedEvent>(_submit);
    on<AttendanceCorrectionResetEvent>(
      (event, emit) => emit(const AttendanceCorrectionState()),
    );
  }

  final CreateAttendanceCorrectionUseCase _createAttendanceCorrectionUseCase;

  Future<void> _submit(
    AttendanceCorrectionSubmittedEvent event,
    Emitter<AttendanceCorrectionState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const AttendanceCorrectionState(status: StateStatus.loading()));
    final result = await _createAttendanceCorrectionUseCase(event.request);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(
        AttendanceCorrectionState(status: StateStatus.error(failure)),
      ),
      (attendance) => emit(
        AttendanceCorrectionState(
          status: const StateStatus.success(),
          saved: attendance,
        ),
      ),
    );
  }
}
