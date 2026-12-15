import 'package:client_attendance/src/common/domain/entities/event_check_in_code.dart';
import 'package:client_attendance/src/common/domain/entities/organizer_attendance_summary.dart';
import 'package:client_attendance/src/common/domain/entities/roster_item.dart';
import 'package:client_attendance/src/common/domain/entities/scan_result.dart';
import 'package:core/core.dart';

/// The `attendances_*` operations of the `/v1` contract (BRQ-06); the
/// implementation talks to the generated client.
abstract interface class AttendanceRepository {
  /// The event's QR code (Organizer only).
  FutureEither<EventCheckInCode> getQrCode(String eventId);

  /// The Organizer's counters.
  FutureEither<OrganizerAttendanceSummary> getSummary(String eventId);

  /// Submits a scan of [token] for [eventId]. The same [idempotencyKey] is
  /// sent on every retry of one scan.
  FutureEither<ScanResult> submitScan(
    String eventId, {
    required String token,
    required bool joinAndCheckIn,
    required String idempotencyKey,
  });

  /// One page of «Кто был» (Organizer only), the Organizer's row first.
  FutureEither<RosterPage> listRoster(
    String eventId, {
    required int page,
    required int limit,
  });

  /// Ticks and unticks participants (Organizer only) and returns the new
  /// counters. [confirmQrRemoval] must be true to remove a record made by a
  /// scan (S3 step 1).
  FutureEither<OrganizerAttendanceSummary> submitCheckOff(
    String eventId, {
    required List<String> markUserIds,
    required List<String> unmarkUserIds,
    required bool confirmQrRemoval,
  });
}
