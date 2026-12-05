import 'package:client_attendance/src/common/domain/entities/pending_scan.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The scans of one user waiting for a connection, on the device. Scans of
/// another user are never read or sent (a shared phone).
abstract interface class PendingScanRepository {
  FutureEither<List<PendingScan>> list(String userId);

  FutureEither<Unit> add(String userId, PendingScan scan);

  FutureEither<Unit> remove(String userId, String scanId);
}
