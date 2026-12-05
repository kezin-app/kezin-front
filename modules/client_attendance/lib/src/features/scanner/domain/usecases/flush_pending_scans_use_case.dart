import 'package:client_attendance/src/common/domain/entities/pending_scan.dart';
import 'package:client_attendance/src/common/domain/entities/scan_result.dart';
import 'package:client_attendance/src/common/domain/failures/attendance_failure.dart';
import 'package:client_attendance/src/common/domain/repositories/attendance_repository.dart';
import 'package:client_attendance/src/common/domain/repositories/pending_scan_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class FlushPendingScansParams extends Equatable {
  const FlushPendingScansParams(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}

/// Sends the scans queued while the device was offline (BRQ-06 A5, AC4,
/// NFR-04), oldest first, each with its own id so a scan the server already
/// took is answered with its first result and nothing is counted twice. A
/// scan leaves the queue when the server answered it (taken or refused: the
/// window has closed, another event, ...) or when it is older than
/// [maxAge]; a failure of the connection stops the run and keeps the rest
/// for the next try. Returns how many scans left the queue; a queue that
/// cannot be read or changed is a failure.
@lazySingleton
class FlushPendingScansUseCase extends UseCase<int, FlushPendingScansParams> {
  FlushPendingScansUseCase(this._repository, this._queue);

  /// A queued scan older than this is dropped: the QR window (end + 2 h) is
  /// long past for any event.
  static const Duration maxAge = Duration(hours: 48);

  final AttendanceRepository _repository;
  final PendingScanRepository _queue;

  @override
  FutureEither<int> call(FlushPendingScansParams params) async {
    final listed = await _queue.list(params.userId);
    final unreadable = _failureOf(listed);
    if (unreadable != null) return Left(unreadable);
    final scans = listed.getOrElse(() => const []);
    final now = DateTime.now().toUtc();
    var done = 0;
    for (final scan in scans) {
      if (now.difference(scan.scannedAt) <= maxAge) {
        final failure = _failureOf(await _send(scan));
        if (failure != null && !_isFinal(failure)) break;
      }
      final removed = _failureOf(await _queue.remove(params.userId, scan.id));
      if (removed != null) return Left(removed);
      done++;
    }
    return Right(done);
  }

  FutureEither<ScanResult> _send(PendingScan scan) => _repository.submitScan(
    scan.eventId,
    token: scan.token,
    joinAndCheckIn: scan.joinAndCheckIn,
    idempotencyKey: scan.id,
  );

  static Failure? _failureOf<T>(Either<Failure, T> result) =>
      result.fold((failure) => failure, (_) => null);

  /// A refusal of the server is an answer; a lost connection, a busy server
  /// or a first try still running is not.
  bool _isFinal(Failure failure) =>
      failure is AttendanceFailure &&
      failure.reason != AttendanceFailureReason.inProgress;
}
