import 'package:client_attendance/src/common/domain/entities/organizer_attendance_summary.dart';
import 'package:client_attendance/src/common/domain/repositories/attendance_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Gives the event page and My events the Organizer's counters through the
/// `AttendanceCountReader` contract of `shared`, so they do not import this
/// module (BRQ-06 S2 step 2, R8, AC15).
@Singleton(as: AttendanceCountReader)
class AttendanceCountReaderImpl implements AttendanceCountReader {
  AttendanceCountReaderImpl(this._repository);

  final AttendanceRepository _repository;

  @override
  FutureEither<AttendanceCount> read(String eventId) async =>
      (await _repository.getSummary(eventId)).map(
        (summary) => AttendanceCount(
          marked: summary.markedCount,
          total: summary.totalCount,
          isClosed: summary.phase == CheckOffPhase.closed,
          isNotRecorded:
              summary.phase == CheckOffPhase.closed &&
              summary.recordingStatus == RecordingStatus.notRecorded,
        ),
      );
}
