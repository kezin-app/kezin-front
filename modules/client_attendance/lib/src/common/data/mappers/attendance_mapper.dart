import 'package:client_attendance/src/common/attendance/data/api/kezin_attendance_api.dart'
    as api;
import 'package:client_attendance/src/common/domain/entities/attendance_summary.dart';
import 'package:client_attendance/src/common/domain/entities/event_qr_code.dart';
import 'package:client_attendance/src/common/domain/entities/scan_result.dart';

extension AttendanceQrCodeResponseX on api.AttendanceQrCodeResponse {
  EventQrCode toEntity() => EventQrCode(
    token: token,
    validFrom: validFrom,
    validTo: validTo,
    state: EventQrState.fromKey(state),
  );
}

extension AttendanceSummaryResponseX on api.AttendanceSummaryResponse {
  AttendanceSummary toEntity() => AttendanceSummary(
    markedCount: markedCount,
    totalCount: totalCount,
    phase: CheckOffPhase.fromKey(phase),
    recordingStatus: RecordingStatus.fromKey(recordingStatus),
    checkOffOpensAt: checkOffOpensAt,
    checkOffClosesAt: checkOffClosesAt,
  );
}

extension AttendanceScanResponseX on api.AttendanceScanResponse {
  ScanResult toEntity() => ScanResult(ScanOutcome.fromKey(result));
}
