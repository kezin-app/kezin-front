import 'package:client_attendance/src/common/domain/entities/pending_scan.dart';
import 'package:client_attendance/src/common/domain/entities/scan_result.dart';
import 'package:client_attendance/src/common/domain/repositories/attendance_repository.dart';
import 'package:client_attendance/src/common/domain/repositories/pending_scan_repository.dart';
import 'package:client_attendance/src/common/domain/services/id_generator.dart';
import 'package:client_attendance/src/common/domain/usecases/tracked_attendance_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class SubmitScanParams extends Equatable {
  const SubmitScanParams({
    required this.userId,
    required this.eventId,
    required this.token,
    this.joinAndCheckIn = false,
  });

  final String userId;
  final String eventId;
  final String token;

  /// True after the user confirmed «Записаться и отметиться» (Story 108.3).
  final bool joinAndCheckIn;

  @override
  List<Object?> get props => [userId, eventId, token, joinAndCheckIn];
}

/// Sends a scan of the event QR (BRQ-06 S1 steps 2-3, A5, AC1, AC4). Every
/// scan gets one id that is its `client_scan_id` and `Idempotency-Key`. With
/// no connection the scan is kept on the device and the result is `queued`
/// ("Will be sent when online"); `FlushPendingScansUseCase` sends it later
/// with the same id. Any answer of the server, including a refusal, is the
/// result: nothing is queued for it.
@lazySingleton
class SubmitScanUseCase
    extends TrackedAttendanceUseCase<ScanResult, SubmitScanParams> {
  SubmitScanUseCase(this._repository, this._queue, this._ids);

  final AttendanceRepository _repository;
  final PendingScanRepository _queue;
  final IdGenerator _ids;

  @override
  String get operation => 'submit_scan';

  @override
  FutureEither<ScanResult> execute(SubmitScanParams params) async {
    final id = _ids.newId();
    final noId = id.fold<Failure?>((failure) => failure, (_) => null);
    if (noId != null) return Left(noId);
    final scan = PendingScan(
      id: id.getOrElse(() => ''),
      eventId: params.eventId,
      token: params.token,
      joinAndCheckIn: params.joinAndCheckIn,
      scannedAt: DateTime.now().toUtc(),
    );
    final result = await _repository.submitScan(
      scan.eventId,
      token: scan.token,
      joinAndCheckIn: scan.joinAndCheckIn,
      idempotencyKey: scan.id,
    );
    final failure = result.fold<Failure?>((failure) => failure, (_) => null);
    if (failure is NoConnectionFailure || failure is TimeoutFailure) {
      final queued = await _queue.add(params.userId, scan);
      return queued.map((_) => const ScanResult(ScanOutcome.queued));
    }
    return result;
  }
}
