import 'package:admin_api/admin_api.dart';
import 'package:admin_events/src/common/data/fakes/fake_admin_api_error.dart';
import 'package:admin_events/src/common/data/fakes/fake_event_seed.dart';
import 'package:admin_events/src/common/data/fakes/fake_event_store.dart';
import 'package:admin_events/src/features/events/data/datasources/attendance_remote_data_source.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded stand-in for the staff attendance operations until the
/// attendances backend serves them. It plays the server: it answers the
/// Attendance tab of an event with the Organizer's automatic record (always
/// locked) and every participant's record and earlier corrections, says it
/// is read-only until end + 24 h (`inside_window`) and for Support
/// (`role_read_only`), and answers a cancelled or unpublished event with
/// `ATTENDANCE_NOT_AVAILABLE` and a missing one with `EVENT_NOT_FOUND`
/// (BRQ-13 S7 step 1, A20, A22, AC16).
@Singleton(as: AttendanceRemoteDataSource)
class FakeAttendanceRemoteDataSource implements AttendanceRemoteDataSource {
  FakeAttendanceRemoteDataSource(
    FakeEventStore store,
    AdminStaffSessionContract session,
  ) : this.withStore(
        store,
        session,
        delay: const Duration(milliseconds: 300),
      );

  @visibleForTesting
  FakeAttendanceRemoteDataSource.withStore(
    this._store,
    this._session, {
    this.delay = Duration.zero,
  });

  final FakeEventStore _store;
  final AdminStaffSessionContract? _session;
  final Duration delay;
  final Map<String, List<_Row>> _rows = {};

  static const _window = Duration(hours: 24);

  static const _names = [
    'Timur B.',
    'Ainur Z.',
    'Ruslan N.',
    'Madina O.',
    'Yerlan S.',
    'Saltanat R.',
    'Bolat A.',
    'Zarina K.',
  ];

  @override
  Future<AdminAttendanceResponse> get(String eventId) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    return _response(_checked(eventId, 'GET'));
  }

  /// The event, or the error the server answers for it.
  AdminEventResponse _checked(String eventId, String method) {
    final event = _store.find(eventId);
    final path = '/v1/admin/events/$eventId/attendance';
    if (event == null) {
      throw fakeAdminApiError(
        path: path,
        method: method,
        statusCode: 404,
        errorCode: 'EVENT_NOT_FOUND',
      );
    }
    if (event.state != EventState.published &&
        event.state != EventState.completed) {
      throw fakeAdminApiError(
        path: path,
        method: method,
        statusCode: 409,
        errorCode: 'ATTENDANCE_NOT_AVAILABLE',
      );
    }
    return event;
  }

  List<_Row> _rowsOf(AdminEventResponse event) =>
      _rows.putIfAbsent(event.eventId, () => _seedRows(event));

  AdminAttendanceResponse _response(AdminEventResponse event) {
    final now = _store.now().toUtc();
    final closesAt = event.endAt.add(_window);
    final role = _session?.currentStaff?.role;
    final mayCorrect = role != null && role != AdminStaffRole.support;
    final insideWindow = now.isBefore(closesAt);
    final rows = _rowsOf(event);
    final records = rows.where((row) => row.record != null).length;
    return AdminAttendanceResponse(
      eventId: event.eventId,
      recordingStatus: event.recordingStatus,
      windowClosesAt: closesAt,
      editable: !insideWindow && mayCorrect,
      readOnlyReason: insideWindow
          ? AdminAttendanceResponseReadOnlyReason.insideWindow
          : mayCorrect
          ? null
          : AdminAttendanceResponseReadOnlyReason.roleReadOnly,
      confirmationsCount: records == 0 ? null : records,
      participantRecordsCount: records,
      author: AdminAttendanceAuthorRow(
        person: event.organizer,
        record: AdminAttendanceRecord(
          recordId: 'record-author-${event.eventId}',
          methods: const [AdminAttendanceMethod.author],
          createdBy: event.organizer,
          createdByKind: AdminAttendanceRecordCreatedByKind.system,
          createdAt: event.startAt,
        ),
        locked: AdminAttendanceAuthorRowLocked.true2,
      ),
      participants: [
        for (final row in rows)
          AdminAttendanceParticipantRow(
            person: row.person,
            record: row.record,
            corrections: List.unmodifiable(row.corrections),
          ),
      ],
    );
  }

  /// The participants of an event and who has a record.
  List<_Row> _seedRows(AdminEventResponse event) {
    final count = event.counts.goingCount;
    final number = int.tryParse(event.eventId.split('-').last) ?? 0;
    final withRecord = switch (event.eventId) {
      final id when id == FakeEventSeed.insideWindow => 6,
      final id when id == FakeEventSeed.recorded => 5,
      final id when id == FakeEventSeed.oneRecord => 1,
      _ => 0,
    };
    const staff = PersonRef(
      userId: '40000000-0000-4000-8000-000000000001',
      displayName: 'Dana (moderator)',
      avatar: null,
      isDeleted: false,
    );
    return [
      for (var index = 0; index < count; index++)
        _seedRow(event, number, index, withRecord, staff),
    ];
  }

  _Row _seedRow(
    AdminEventResponse event,
    int number,
    int index,
    int withRecord,
    PersonRef staff,
  ) {
    final userId = (number * 100 + index).toString().padLeft(12, '0');
    final person = PersonRef(
      userId: '30000000-0000-4000-8000-$userId',
      displayName: _names[index % _names.length],
      avatar: null,
      isDeleted: false,
    );
    // The last participant of the recorded event got a record from a
    // moderator after the window, with the reason on the correction.
    final corrected =
        event.eventId == FakeEventSeed.recorded && index == withRecord;
    final correctedAt = event.endAt.add(const Duration(days: 2));
    final correction = AdminAttendanceCorrectionEntry(
      correctionId: 'correction-${event.eventId}-$index',
      action: AdminAttendanceCorrectionEntryAction.add,
      method: AdminAttendanceMethod.moderator,
      actor: staff,
      actorKind: AdminAttendanceCorrectionEntryActorKind.moderator,
      reason: 'The Organizer confirmed by message that this person came.',
      caseId: null,
      createdAt: correctedAt,
    );
    AdminAttendanceRecord? record;
    if (index < withRecord) {
      record = AdminAttendanceRecord(
        recordId: 'record-${event.eventId}-$index',
        methods: index.isEven
            ? const [AdminAttendanceMethod.qr]
            : const [
                AdminAttendanceMethod.qr,
                AdminAttendanceMethod.checkoff,
              ],
        createdBy: event.organizer,
        createdByKind: AdminAttendanceRecordCreatedByKind.organizer,
        createdAt: event.endAt.add(const Duration(minutes: 20)),
      );
    } else if (corrected) {
      record = AdminAttendanceRecord(
        recordId: 'record-${event.eventId}-$index',
        methods: const [AdminAttendanceMethod.moderator],
        createdBy: staff,
        createdByKind: AdminAttendanceRecordCreatedByKind.moderator,
        createdAt: correctedAt,
      );
    }
    return _Row(
      person: person,
      record: record,
      corrections: [if (corrected) correction],
    );
  }
}

class _Row {
  _Row({
    required this.person,
    required this.record,
    required this.corrections,
  });

  final PersonRef person;
  AdminAttendanceRecord? record;
  List<AdminAttendanceCorrectionEntry> corrections;
}
