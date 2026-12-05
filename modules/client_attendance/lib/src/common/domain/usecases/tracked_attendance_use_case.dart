import 'dart:async';

import 'package:client_attendance/src/common/domain/analytics/attendance_events.dart';
import 'package:client_attendance/src/common/domain/failures/attendance_failure.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

/// An attendance use case: [execute] does the work; this class returns its
/// result, tracks a failure once (an expected refusal such as a closed window
/// is an answer, not a failure).
abstract class TrackedAttendanceUseCase<T, Params> extends UseCase<T, Params> {
  /// The operation name of the failure event, for example `get_qr`.
  String get operation;

  FutureEither<T> execute(Params params);

  @override
  FutureEither<T> call(Params params) async {
    final result = await execute(params);
    result.fold((failure) {
      if (failure is! AttendanceFailure) {
        unawaited(
          Analytics.track(AttendanceUseCaseEvent.failure(operation, failure)),
        );
      }
    }, (_) {});
    return result;
  }
}

/// The event an attendance use case works on.
class AttendanceEventParams extends Equatable {
  const AttendanceEventParams(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}
