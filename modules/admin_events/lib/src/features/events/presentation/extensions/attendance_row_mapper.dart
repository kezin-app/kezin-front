import 'package:admin_events/gen/l10n/admin_events_localizations.dart';
import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_formatter.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_labels_x.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/ui_desktop.dart';

/// Writes the Attendance tab of an event as the rows of
/// `KezinAttendanceTable` in the interface language (BRQ-13 S7 step 1). Pure
/// display: the methods, authors, times and corrections are the server's.
class AttendanceRowMapper {
  const AttendanceRowMapper({required this.l10n});

  final AdminEventsLocalizations l10n;

  EventFormatter get _format => EventFormatter(l10n);

  /// The Organizer's automatic record first (read-only, A22), then every
  /// participant in the order the server sent them. [actions] gives the
  /// controls of a participant's row (none for a read-only tab).
  List<KezinAttendanceRow> rows(
    EventAttendance attendance, {
    List<Widget> Function(AttendanceParticipant participant)? actions,
  }) => [
    _authorRow(attendance),
    for (final participant in attendance.participants)
      _participantRow(participant, actions?.call(participant) ?? const []),
  ];

  String _personLabel(AttendancePerson person) =>
      person.isDeleted ? l10n.eventsDeletedUser : person.displayName;

  String _actorLabel(AttendancePerson person, AttendanceActorKind kind) =>
      kind == AttendanceActorKind.system
      ? kind.label(l10n)
      : l10n.attendanceActor(_personLabel(person), kind.label(l10n));

  KezinAttendanceRow _authorRow(EventAttendance attendance) {
    final record = attendance.authorRecord;
    return KezinAttendanceRow(
      id: 'author:${attendance.author.userId}',
      personLabel: l10n.attendanceOrganizerRow(_personLabel(attendance.author)),
      recordLabel: l10n.attendanceRecorded,
      hasRecord: true,
      methodsLabel: record == null
          ? l10n.attendanceMethodAuthor
          : record.methods.map((method) => method.label(l10n)).join(', '),
      createdByLabel: record == null
          ? l10n.eventActorSystem
          : _actorLabel(record.createdBy, record.createdByKind),
      createdAtLabel: record == null
          ? null
          : _format.dateTime(record.createdAt),
      lockedLabel: l10n.attendanceAuthorLocked,
    );
  }

  KezinAttendanceRow _participantRow(
    AttendanceParticipant participant,
    List<Widget> actions,
  ) {
    final record = participant.record;
    return KezinAttendanceRow(
      id: participant.person.userId,
      personLabel: _personLabel(participant.person),
      recordLabel: record == null
          ? l10n.attendanceNoRecord
          : l10n.attendanceRecorded,
      hasRecord: record != null,
      methodsLabel: record?.methods
          .map((method) => method.label(l10n))
          .join(', '),
      createdByLabel: record == null
          ? null
          : _actorLabel(record.createdBy, record.createdByKind),
      createdAtLabel: record == null
          ? null
          : _format.dateTime(record.createdAt),
      corrections: [
        for (final correction in participant.corrections)
          KezinAttendanceCorrectionLine(
            actionLabel: switch (correction.action) {
              AttendanceCorrectionAction.add => l10n.attendanceCorrectionAdded,
              AttendanceCorrectionAction.remove =>
                l10n.attendanceCorrectionRemoved,
            },
            actorLabel: _actorLabel(correction.actor, correction.actorKind),
            timeLabel: _format.dateTime(correction.createdAt),
            reasonLabel: correction.reason,
            caseLabel: correction.caseId == null
                ? null
                : l10n.attendanceCorrectionFromCase,
          ),
      ],
      actions: actions,
    );
  }
}
