import 'package:client_attendance/src/common/domain/entities/attendance_summary.dart';
import 'package:client_attendance/src/common/domain/entities/event_qr_code.dart';
import 'package:client_attendance/src/common/domain/entities/scan_result.dart';
import 'package:core/core.dart';

/// The `attendances_*` operations of the `/v1` contract (BRQ-06). The
/// attendances backend module is not built yet; the implementation talks to
/// the generated client and the screens do not change when it exists.
abstract interface class AttendanceRepository {
  /// The event's QR code (Organizer only).
  FutureEither<EventQrCode> getQrCode(String eventId);

  /// The Organizer's counters.
  FutureEither<AttendanceSummary> getSummary(String eventId);

  /// Submits a scan of [token] for [eventId]. The same [idempotencyKey] is
  /// sent on every retry of one scan.
  FutureEither<ScanResult> submitScan(
    String eventId, {
    required String token,
    required bool joinAndCheckIn,
    required String idempotencyKey,
  });
}
