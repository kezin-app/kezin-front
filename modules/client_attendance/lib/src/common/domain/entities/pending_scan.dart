import 'package:equatable/equatable.dart';

/// A scan made without a connection: kept on the device and sent with the
/// same [id] (the `Idempotency-Key`, `client_scan_id`) on every retry, so a
/// scan the server already took is never counted twice (BRQ-06 A5, AC4,
/// NFR-04).
class PendingScan extends Equatable {
  const PendingScan({
    required this.id,
    required this.eventId,
    required this.token,
    required this.joinAndCheckIn,
    required this.scannedAt,
  });

  final String id;
  final String eventId;
  final String token;
  final bool joinAndCheckIn;
  final DateTime scannedAt;

  @override
  List<Object?> get props => [id, eventId, token, joinAndCheckIn, scannedAt];
}
