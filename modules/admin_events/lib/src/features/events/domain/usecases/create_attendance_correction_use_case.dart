import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_events/src/features/events/domain/analytics/attendance_events.dart';
import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/domain/repositories/attendance_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Adds a record for a participant without one, or removes a participant's
/// record, after the Organizer's window, with a reason (BRQ-13 S7 steps
/// 2-3, R13, A19, AC16). Only super admin, admin and moderator correct;
/// with Support (or nobody signed in) it makes no request and fails as
/// forbidden. An empty reason is refused before any request as
/// `ATTENDANCE_CORRECTION_REASON_REQUIRED`, a reason outside 5 to 500
/// characters as `VALIDATION_ERROR`. The window, the participant, the
/// locked Organizer record and the case link are the server's to check; the
/// recalculation of reliability, attendance rate, «Посещено» and metrics
/// is the server's too, and nothing is computed here. The correction is
/// logged by the server and cannot be edited or deleted (R6).
@lazySingleton
class CreateAttendanceCorrectionUseCase
    extends UseCase<EventAttendance, AttendanceCorrectionRequest> {
  CreateAttendanceCorrectionUseCase(this._repository, this._session);

  final AttendanceRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<EventAttendance> call(
    AttendanceCorrectionRequest params,
  ) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role == AdminStaffRole.support) {
      return Left(_failure(source, 403, 'FORBIDDEN'));
    }
    final reason = params.reason.trim();
    if (reason.isEmpty) {
      return Left(
        _failure(source, 422, 'ATTENDANCE_CORRECTION_REASON_REQUIRED'),
      );
    }
    if (reason.length < AttendanceRules.reasonMinLength ||
        reason.length > AttendanceRules.reasonMaxLength) {
      return Left(_failure(source, 422, 'VALIDATION_ERROR'));
    }
    final caseId = params.caseId?.trim();
    final result = await _repository.createCorrection(
      AttendanceCorrectionRequest(
        eventId: params.eventId,
        userId: params.userId,
        action: params.action,
        reason: reason,
        caseId: caseId == null || caseId.isEmpty ? null : caseId,
      ),
    );
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => AttendanceUseCaseEvent.failure(
            'correct',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
          (_) => AttendanceUseCaseEvent.success(
            'correct',
            properties: {
              'action': params.action.name,
              'from_case': params.caseId != null,
            },
          ),
        ),
      ),
    );
    return result;
  }

  AdminApiFailure _failure(String source, int status, String code) =>
      AdminApiFailure(
        source: source,
        statusCode: status,
        errorCode: code,
        details: FailureDetails(statusCode: status),
      );
}
