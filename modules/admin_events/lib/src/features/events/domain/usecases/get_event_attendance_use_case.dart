import 'dart:async';

import 'package:admin_events/src/features/events/domain/analytics/attendance_events.dart';
import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/domain/repositories/attendance_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Reads the Attendance tab of an event (BRQ-13 S7 step 1, A20, A22, 4.2):
/// the Organizer's automatic record and every participant's record with its
/// earlier corrections. All four roles read it; Support reads only, so for
/// that role (or nobody signed in) the tab is read-only for its role
/// whatever the server said. The window (`editable`, `inside_window`) is the
/// server's and is never counted here. A cancelled event or one with no
/// attendance comes back as `ATTENDANCE_NOT_AVAILABLE`.
@lazySingleton
class GetEventAttendanceUseCase extends UseCase<EventAttendance, String> {
  GetEventAttendanceUseCase(this._repository, this._session);

  final AttendanceRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<EventAttendance> call(String eventId) async {
    final result = await _repository.get(eventId);
    return result.fold(
      (failure) {
        unawaited(
          Analytics.track(
            AttendanceUseCaseEvent.failure(
              'get',
              properties: {
                AnalyticsPropertyKeys.failureType: failure.details?.type.name,
                AnalyticsPropertyKeys.failureSource: failure.source,
              },
            ),
          ),
        );
        return Left(failure);
      },
      (attendance) {
        final role = _session.currentStaff?.role;
        final mayCorrect = role != null && role != AdminStaffRole.support;
        final shaped = !mayCorrect && attendance.editable
            ? attendance.withEditable(
                editable: false,
                readOnlyReason: AttendanceReadOnlyReason.roleReadOnly,
              )
            : attendance;
        unawaited(
          Analytics.track(
            AttendanceUseCaseEvent.success(
              'get',
              properties: {
                'participants': shaped.participants.length,
                'editable': shaped.editable,
              },
            ),
          ),
        );
        return Right(shaped);
      },
    );
  }
}
