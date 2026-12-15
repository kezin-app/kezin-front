import 'package:client_attendance/src/common/domain/entities/event_check_in_code.dart';
import 'package:client_attendance/src/common/domain/entities/organizer_attendance_summary.dart';
import 'package:equatable/equatable.dart';

/// What the QR screen shows: the [code] and, when it could be read, the
/// [summary] behind the counter «Отмечено N из M» (BRQ-06 S1 step 3).
class EventQrView extends Equatable {
  const EventQrView({required this.code, this.summary});

  final EventCheckInCode code;
  final OrganizerAttendanceSummary? summary;

  @override
  List<Object?> get props => [code, summary];
}
