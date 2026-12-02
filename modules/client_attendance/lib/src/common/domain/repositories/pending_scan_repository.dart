import 'package:client_attendance/src/common/domain/entities/pending_scan.dart';

/// The scans of one user waiting for a connection, on the device. Scans of
/// another user are never read or sent (a shared phone).
abstract interface class PendingScanRepository {
  Future<List<PendingScan>> list(String userId);

  Future<void> add(String userId, PendingScan scan);

  Future<void> remove(String userId, String scanId);
}
