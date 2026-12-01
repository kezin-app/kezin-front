import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';

extension AttendancePersonMapper on api.PersonRef {
  AttendancePerson toAttendancePerson() => AttendancePerson(
    userId: userId,
    displayName: displayName,
    isDeleted: isDeleted,
  );
}

extension AttendanceMethodMapper on api.AdminAttendanceMethod {
  AttendanceMethod toEntity() => switch (this) {
    api.AdminAttendanceMethod.qr => AttendanceMethod.qr,
    api.AdminAttendanceMethod.checkoff => AttendanceMethod.checkoff,
    api.AdminAttendanceMethod.moderator => AttendanceMethod.moderator,
    api.AdminAttendanceMethod.author => AttendanceMethod.author,
  };
}

AttendanceActorKind _kindOfRecord(
  api.AdminAttendanceRecordCreatedByKind kind,
) => switch (kind) {
  api.AdminAttendanceRecordCreatedByKind.participant =>
    AttendanceActorKind.participant,
  api.AdminAttendanceRecordCreatedByKind.organizer =>
    AttendanceActorKind.organizer,
  api.AdminAttendanceRecordCreatedByKind.moderator =>
    AttendanceActorKind.moderator,
  api.AdminAttendanceRecordCreatedByKind.system => AttendanceActorKind.system,
};

AttendanceActorKind _kindOfCorrection(
  api.AdminAttendanceCorrectionEntryActorKind kind,
) => switch (kind) {
  api.AdminAttendanceCorrectionEntryActorKind.participant =>
    AttendanceActorKind.participant,
  api.AdminAttendanceCorrectionEntryActorKind.organizer =>
    AttendanceActorKind.organizer,
  api.AdminAttendanceCorrectionEntryActorKind.moderator =>
    AttendanceActorKind.moderator,
  api.AdminAttendanceCorrectionEntryActorKind.system =>
    AttendanceActorKind.system,
};

extension AttendanceRecordMapper on api.AdminAttendanceRecord {
  AttendanceRecord toEntity() => AttendanceRecord(
    recordId: recordId,
    methods: [for (final method in methods) method.toEntity()],
    createdBy: createdBy.toAttendancePerson(),
    createdByKind: _kindOfRecord(createdByKind),
    createdAt: createdAt,
  );
}

extension AttendanceCorrectionMapper on api.AdminAttendanceCorrectionEntry {
  AttendanceCorrection toEntity() => AttendanceCorrection(
    correctionId: correctionId,
    action: switch (action) {
      api.AdminAttendanceCorrectionEntryAction.add =>
        AttendanceCorrectionAction.add,
      api.AdminAttendanceCorrectionEntryAction.remove =>
        AttendanceCorrectionAction.remove,
    },
    method: method.toEntity(),
    actor: actor.toAttendancePerson(),
    actorKind: _kindOfCorrection(actorKind),
    reason: reason,
    caseId: caseId,
    createdAt: createdAt,
  );
}

extension EventAttendanceMapper on api.AdminAttendanceResponse {
  EventAttendance toEntity() => EventAttendance(
    eventId: eventId,
    recordingStatus: switch (recordingStatus) {
      api.RecordingStatus.pending => EventRecordingStatus.pending,
      api.RecordingStatus.recorded => EventRecordingStatus.recorded,
      api.RecordingStatus.notRecorded => EventRecordingStatus.notRecorded,
    },
    windowClosesAt: windowClosesAt,
    editable: editable,
    readOnlyReason: switch (readOnlyReason) {
      api.AdminAttendanceResponseReadOnlyReason.insideWindow =>
        AttendanceReadOnlyReason.insideWindow,
      api.AdminAttendanceResponseReadOnlyReason.roleReadOnly =>
        AttendanceReadOnlyReason.roleReadOnly,
      null => null,
    },
    confirmationsCount: confirmationsCount,
    participantRecordsCount: participantRecordsCount,
    author: author.person.toAttendancePerson(),
    authorRecord: author.record?.toEntity(),
    participants: [
      for (final row in participants)
        AttendanceParticipant(
          person: row.person.toAttendancePerson(),
          record: row.record?.toEntity(),
          corrections: [
            for (final correction in row.corrections) correction.toEntity(),
          ],
        ),
    ],
  );
}
