import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:equatable/equatable.dart';

/// How a participant's presence was recorded (BRQ-06 4.7).
enum AttendanceMethod { qr, checkoff, moderator, author }

/// Who made a record or a correction.
enum AttendanceActorKind { participant, organizer, moderator, system }

enum AttendanceCorrectionAction { add, remove }

/// Why the Attendance tab cannot be edited (BRQ-13 A20, 4.2).
enum AttendanceReadOnlyReason {
  /// The event ended less than 24 hours ago: the Organizer corrects in the
  /// app until end + 24 h (AC16).
  insideWindow,

  /// The signed-in role reads attendance only.
  roleReadOnly,
}

/// Rules of the Attendance tab.
abstract final class AttendanceRules {
  /// A correction reason is 5 to 500 characters (A19, AC16).
  static const reasonMinLength = 5;
  static const reasonMaxLength = 500;
}

/// What a moderator asks for: add a record for a participant without one,
/// or remove a participant's record, with a reason (BRQ-13 S7 steps 2-3,
/// R13, A19). [caseId] is the dispute case the tab was opened from.
class AttendanceCorrectionRequest extends Equatable {
  const AttendanceCorrectionRequest({
    required this.eventId,
    required this.userId,
    required this.action,
    required this.reason,
    this.caseId,
  });

  final String eventId;
  final String userId;
  final AttendanceCorrectionAction action;
  final String reason;
  final String? caseId;

  @override
  List<Object?> get props => [eventId, userId, action, reason, caseId];
}

class AttendancePerson extends Equatable {
  const AttendancePerson({
    required this.userId,
    required this.displayName,
    required this.isDeleted,
  });

  final String userId;
  final String displayName;
  final bool isDeleted;

  @override
  List<Object?> get props => [userId, displayName, isDeleted];
}

/// One Attendance Record: its methods, who created it and when.
class AttendanceRecord extends Equatable {
  const AttendanceRecord({
    required this.recordId,
    required this.methods,
    required this.createdBy,
    required this.createdByKind,
    required this.createdAt,
  });

  final String recordId;
  final List<AttendanceMethod> methods;
  final AttendancePerson createdBy;
  final AttendanceActorKind createdByKind;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    recordId,
    methods,
    createdBy,
    createdByKind,
    createdAt,
  ];
}

/// One earlier correction of a participant's record. Entries are
/// immutable: there is no edit or delete (BRQ-13 R6).
class AttendanceCorrection extends Equatable {
  const AttendanceCorrection({
    required this.correctionId,
    required this.action,
    required this.method,
    required this.actor,
    required this.actorKind,
    required this.reason,
    required this.caseId,
    required this.createdAt,
  });

  final String correctionId;
  final AttendanceCorrectionAction action;
  final AttendanceMethod method;
  final AttendancePerson actor;
  final AttendanceActorKind actorKind;
  final String? reason;
  final String? caseId;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    correctionId,
    action,
    method,
    actor,
    actorKind,
    reason,
    caseId,
    createdAt,
  ];
}

class AttendanceParticipant extends Equatable {
  const AttendanceParticipant({
    required this.person,
    required this.record,
    required this.corrections,
  });

  final AttendancePerson person;
  final AttendanceRecord? record;
  final List<AttendanceCorrection> corrections;

  @override
  List<Object?> get props => [person, record, corrections];
}

/// The Attendance tab of an event (BRQ-13 S7 step 1, A20, A22): the
/// Organizer's automatic record, every participant's record with its earlier
/// corrections, and whether staff may correct it. The recalculation of
/// reliability, attendance rate and metrics is the server's.
class EventAttendance extends Equatable {
  const EventAttendance({
    required this.eventId,
    required this.recordingStatus,
    required this.windowClosesAt,
    required this.editable,
    required this.readOnlyReason,
    required this.confirmationsCount,
    required this.participantRecordsCount,
    required this.author,
    required this.authorRecord,
    required this.participants,
  });

  final String eventId;
  final EventRecordingStatus recordingStatus;

  /// End + 24 h as the server sent it: the Organizer corrects in the app
  /// until then.
  final DateTime windowClosesAt;

  /// True only after the window, for a non-cancelled event and for roles
  /// that may correct.
  final bool editable;
  final AttendanceReadOnlyReason? readOnlyReason;
  final int? confirmationsCount;
  final int participantRecordsCount;

  /// The Organizer, whose automatic record is always locked (A22).
  final AttendancePerson author;
  final AttendanceRecord? authorRecord;
  final List<AttendanceParticipant> participants;

  EventAttendance withEditable({
    required bool editable,
    AttendanceReadOnlyReason? readOnlyReason,
  }) => EventAttendance(
    eventId: eventId,
    recordingStatus: recordingStatus,
    windowClosesAt: windowClosesAt,
    editable: editable,
    readOnlyReason: readOnlyReason,
    confirmationsCount: confirmationsCount,
    participantRecordsCount: participantRecordsCount,
    author: author,
    authorRecord: authorRecord,
    participants: participants,
  );

  @override
  List<Object?> get props => [
    eventId,
    recordingStatus,
    windowClosesAt,
    editable,
    readOnlyReason,
    confirmationsCount,
    participantRecordsCount,
    author,
    authorRecord,
    participants,
  ];
}
