import 'dart:async';

import 'package:client_attendance/src/common/domain/analytics/attendance_events.dart';
import 'package:client_attendance/src/common/domain/failures/attendance_failure.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

/// An attendance use case: [execute] does the work; this class returns its
/// result, tracks a failure once (an expected refusal such as a closed window
/// is an answer, not a failure) and turns a throw into an unknown failure.
abstract class TrackedAttendanceUseCase<T, Params> extends UseCase<T, Params> {
  /// The operation name of the failure event, for example `get_qr`.
  String get operation;

  FutureEither<T> execute(Params params);

  @override
  FutureEither<T> call(Params params) async {
    try {
      final result = await execute(params);
      result.fold((failure) {
        if (failure is! AttendanceFailure) {
          unawaited(
            Analytics.track(AttendanceUseCaseEvent.failure(operation, failure)),
          );
        }
      }, (_) {});
      return result;
    } on Object {
      // A repository must not throw; if one does, the screen shows an error.
      final failure = UnknownFailure(source: '$runtimeType');
      unawaited(
        Analytics.track(AttendanceUseCaseEvent.failure(operation, failure)),
      );
      return Left(failure);
    }
  }
}

/// The event an attendance use case works on.
class AttendanceEventParams extends Equatable {
  const AttendanceEventParams(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}
