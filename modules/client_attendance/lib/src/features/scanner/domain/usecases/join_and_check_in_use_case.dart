import 'dart:async';

import 'package:client_attendance/src/common/domain/entities/scan_result.dart';
import 'package:client_attendance/src/common/domain/repositories/attendance_repository.dart';
import 'package:client_attendance/src/common/domain/services/id_generator.dart';
import 'package:client_attendance/src/common/domain/usecases/tracked_attendance_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class JoinAndCheckInParams extends Equatable {
  const JoinAndCheckInParams({
    required this.eventId,
    required this.token,
    required this.gate,
  });

  final String eventId;
  final String token;

  /// The checks before the first join: phone, then the risk acknowledgment
  /// (Story 104.1).
  final BeforeFirstJoinGate gate;

  @override
  List<Object?> get props => [eventId, token, gate];
}

/// «Записаться и отметиться» (BRQ-06 A2, AC12; BRQ-05 A13, R7, AC16): the
/// "before the first join" gate of Story 104.1 runs first, then the scan is
/// sent with `join_and_check_in` and one `Idempotency-Key`. The server
/// creates the participation, the Attendance Confirmation and the record
/// together, so "I'm coming" is never asked. A user who backs out of the gate
/// ends with `joinDeclined` and nothing is sent. Unlike a plain scan, a join
/// is a deliberate action and is never queued offline. A success is counted
/// as the anonymous `join` counter (BRQ-14 S4).
@lazySingleton
class JoinAndCheckInUseCase
    extends TrackedAttendanceUseCase<ScanResult, JoinAndCheckInParams> {
  JoinAndCheckInUseCase(this._repository, this._ids);

  final AttendanceRepository _repository;
  final IdGenerator _ids;

  @override
  String get operation => 'join_and_check_in';

  @override
  FutureEither<ScanResult> execute(JoinAndCheckInParams params) async {
    final gate = await params.gate.ensure(AcknowledgmentKind.participant);
    final failure = gate.fold<Failure?>((failure) => failure, (_) => null);
    if (failure != null) return Left(failure);
    final passed = gate.getOrElse(() => false);
    if (!passed) return const Right(ScanResult(ScanOutcome.joinDeclined));
    final key = _ids.newId();
    final noKey = key.fold<Failure?>((failure) => failure, (_) => null);
    if (noKey != null) return Left(noKey);
    final result = await _repository.submitScan(
      params.eventId,
      token: params.token,
      joinAndCheckIn: true,
      idempotencyKey: key.getOrElse(() => ''),
    );
    result.fold(
      (_) {},
      (scan) {
        if (scan.outcome == ScanOutcome.joinedAndCheckedIn) {
          unawaited(
            Analytics.track(ProductAnalyticsEvent(ProductAnalyticsName.join)),
          );
        }
      },
    );
    return result;
  }
}
