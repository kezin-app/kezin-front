part of 'attendance_correction_bloc.dart';

sealed class AttendanceCorrectionEvent extends Equatable {
  const AttendanceCorrectionEvent();

  @override
  List<Object?> get props => const [];
}

final class AttendanceCorrectionSubmittedEvent
    extends AttendanceCorrectionEvent {
  const AttendanceCorrectionSubmittedEvent(this.request);

  final AttendanceCorrectionRequest request;

  @override
  List<Object?> get props => [request];
}

/// A dialog opens: forget the last result.
final class AttendanceCorrectionResetEvent extends AttendanceCorrectionEvent {
  const AttendanceCorrectionResetEvent();
}
