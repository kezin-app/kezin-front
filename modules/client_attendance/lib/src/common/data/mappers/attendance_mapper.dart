import 'package:client_attendance/src/common/attendance/data/api/kezin_attendance_api.dart'
    as api;
import 'package:client_attendance/src/common/domain/entities/event_check_in_code.dart';
import 'package:client_attendance/src/common/domain/entities/organizer_attendance_summary.dart';
import 'package:client_attendance/src/common/domain/entities/roster_item.dart';
import 'package:client_attendance/src/common/domain/entities/scan_result.dart';

extension AttendanceQrCodeResponseX on api.AttendanceQrCodeResponse {
  EventCheckInCode toEntity() => EventCheckInCode(
    token: token,
    validFrom: validFrom,
    validTo: validTo,
    state: EventQrState.fromKey(state),
  );
}

extension AttendanceSummaryResponseX on api.AttendanceSummaryResponse {
  OrganizerAttendanceSummary toEntity() => OrganizerAttendanceSummary(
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

extension AttendanceRosterPageResponseX on api.AttendanceRosterPageResponse {
  RosterPage toEntity() => RosterPage(
    items: [
      for (final item in items)
        RosterItem(
          userId: item.person.userId,
          displayName: item.person.displayName,
          avatarUrl: item.person.avatar?.url,
          isOrganizer: item.isOrganizer,
          attended: item.attended,
          locked: item.locked,
          editable: item.editable,
          methods: item.methods.toSet(),
        ),
    ],
    hasNext: pagination.hasNext,
  );
}
