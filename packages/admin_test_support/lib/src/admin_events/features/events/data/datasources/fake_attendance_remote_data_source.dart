// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_events/src/features/events/data/datasources/attendance_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_events/common/data/fakes/fake_event_seed.dart';
import 'package:admin_test_support/src/admin_events/common/data/fakes/fake_event_store.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the staff attendance operations until the
/// attendances backend serves them. It plays the server: it answers the
/// Attendance tab of an event with the Organizer's automatic record (always
/// locked) and every participant's record and earlier corrections, says it
/// is read-only until end + 24 h (`inside_window`) and for Support
/// (`role_read_only`), and answers a cancelled or unpublished event with
/// `ATTENDANCE_NOT_AVAILABLE` and a missing one with `EVENT_NOT_FOUND`
/// (BRQ-13 S7 step 1, A20, A22, AC16). A correction after the window adds or
/// removes a participant's record, keeps the correction entry (never edited
/// or deleted, R6), recomputes the recording status from participant records
/// only and refuses the cases of BRQ-13 A19-A22 with their error codes.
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

  /// The operations a widget test can hold, count and fail through
  /// `FakeCallControl`.
  static const getOp = 'attendance.get';
  static const correctOp = 'attendance.correct';

  Future<void> _wait(String operation) async {
    await FakeCallControl.instance.enter(operation);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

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
    await _wait(getOp);
    return _response(_checked(eventId, 'GET'));
  }

  @override
  Future<AdminAttendanceResponse> createCorrection({
    required String eventId,
    required AdminAttendanceCorrectionRequest body,
  }) async {
    await _wait(correctOp);
    final path = '/v1/admin/events/$eventId/attendance/corrections';
    DioException error(int status, String code) => fakeAdminApiError(
      path: path,
      method: 'POST',
      statusCode: status,
      errorCode: code,
    );
    final staff = _session?.currentStaff;
    if (staff == null || staff.role == AdminStaffRole.support) {
      throw error(403, 'FORBIDDEN');
    }
    final event = _checked(eventId, 'POST');
    final now = _store.now().toUtc();
    if (now.isBefore(event.endAt.add(_window))) {
      throw error(409, 'ATTENDANCE_CORRECTION_WINDOW_OPEN');
    }
    final reason = body.reason.trim();
    if (reason.length < 5 || reason.length > 500) {
      throw error(422, 'ATTENDANCE_CORRECTION_REASON_REQUIRED');
    }
    final caseId = body.caseId;
    if (caseId != null && caseId == FakeEventSeed.invalidCaseId) {
      throw error(422, 'ADMIN_CASE_LINK_INVALID');
    }
    if (body.userId == event.organizer.userId) {
      throw error(409, 'ATTENDANCE_AUTHOR_RECORD_LOCKED');
    }
    final rows = _rowsOf(event);
    final index = rows.indexWhere((row) => row.person.userId == body.userId);
    if (index < 0) throw error(422, 'ATTENDANCE_USER_NOT_PARTICIPANT');
    final row = rows[index];
    final moderator = PersonRef(
      userId: staff.userId,
      displayName: staff.displayName,
      avatar: null,
      isDeleted: false,
    );
    final isAdd = body.action == AdminAttendanceCorrectionRequestAction.add;
    if (isAdd && row.record != null) {
      throw error(409, 'ATTENDANCE_RECORD_ALREADY_EXISTS');
    }
    if (!isAdd && row.record == null) {
      throw error(404, 'ATTENDANCE_RECORD_NOT_FOUND');
    }
    row
      ..record = isAdd
          ? AdminAttendanceRecord(
              recordId: 'record-$eventId-${row.corrections.length + 1}-$index',
              methods: const [AdminAttendanceMethod.moderator],
              createdBy: moderator,
              createdByKind: AdminAttendanceRecordCreatedByKind.moderator,
              createdAt: now,
            )
          : null
      ..corrections = [
        ...row.corrections,
        AdminAttendanceCorrectionEntry(
          correctionId: 'correction-$eventId-$index-${row.corrections.length}',
          action: isAdd
              ? AdminAttendanceCorrectionEntryAction.add
              : AdminAttendanceCorrectionEntryAction.remove,
          method: AdminAttendanceMethod.moderator,
          actor: moderator,
          actorKind: AdminAttendanceCorrectionEntryActorKind.moderator,
          reason: reason,
          caseId: caseId,
          createdAt: now,
        ),
      ];
    // The server recomputes the recording status from participant records
    // only: the Organizer's automatic record does not count (A21).
    _store.setRecordingStatus(
      eventId,
      rows.any((row) => row.record != null)
          ? RecordingStatus.recorded
          : RecordingStatus.notRecorded,
    );
    return _response(_checked(eventId, 'POST'));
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
