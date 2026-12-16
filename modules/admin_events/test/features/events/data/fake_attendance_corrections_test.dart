import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_events/common/data/fakes/fake_event_seed.dart';
import 'package:admin_test_support/src/admin_events/common/data/fakes/fake_event_store.dart';
import 'package:admin_test_support/src/admin_events/features/events/data/datasources/fake_attendance_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/event_fixtures.dart';

class _MockSession extends Mock implements AdminStaffSessionContract {}

String? _code(DioException error) {
  final data = error.response?.data;
  return data is Map ? (data['details'] as Map)['error_code'] as String? : null;
}

void main() {
  late _MockSession session;
  late FakeEventStore store;
  late FakeAttendanceRemoteDataSource source;

  setUp(() {
    session = _MockSession();
    when(() => session.currentStaff).thenReturn(
      const AdminCurrentStaff(
        userId: '40000000-0000-4000-8000-000000000009',
        email: 'm@example.test',
        displayName: 'Moderator Dana',
        role: AdminStaffRole.moderator,
      ),
    );
    store = FakeEventStore.withClock(() => fixtureNow);
    source = FakeAttendanceRemoteDataSource.withStore(store, session);
  });

  AdminAttendanceCorrectionRequest request(
    String userId, {
    AdminAttendanceCorrectionRequestAction action =
        AdminAttendanceCorrectionRequestAction.add,
    String reason = 'The Organizer confirmed by message.',
    String? caseId,
  }) => AdminAttendanceCorrectionRequest(
    action: action,
    userId: userId,
    reason: reason,
    caseId: caseId,
  );

  Future<AdminAttendanceResponse> tab(String eventId) => source.get(eventId);

  Matcher refusal(String code) =>
      throwsA(isA<DioException>().having(_code, 'code', code));

  group('adding a record', () {
    test('creates a moderator record and the correction entry', () async {
      final before = await tab(FakeEventSeed.notRecorded);
      final person = before.participants.first.person;

      final after = await source.createCorrection(
        eventId: FakeEventSeed.notRecorded,
        body: request(person.userId, caseId: 'case-1'),
      );

      final row = after.participants.firstWhere(
        (row) => row.person.userId == person.userId,
      );
      expect(row.record?.methods, [AdminAttendanceMethod.moderator]);
      expect(
        row.record?.createdByKind,
        AdminAttendanceRecordCreatedByKind.moderator,
      );
      expect(row.record?.createdBy.displayName, 'Moderator Dana');
      final correction = row.corrections.single;
      expect(correction.action, AdminAttendanceCorrectionEntryAction.add);
      expect(correction.reason, 'The Organizer confirmed by message.');
      expect(correction.caseId, 'case-1');
      expect(
        correction.actorKind,
        AdminAttendanceCorrectionEntryActorKind.moderator,
      );
    });

    test('a "not recorded" event is recorded after the first record', () async {
      final before = await tab(FakeEventSeed.notRecorded);
      expect(before.recordingStatus, RecordingStatus.notRecorded);

      final after = await source.createCorrection(
        eventId: FakeEventSeed.notRecorded,
        body: request(before.participants.first.person.userId),
      );

      expect(after.recordingStatus, RecordingStatus.recorded);
      expect(after.participantRecordsCount, 1);
      // Read again, as the screen does: the server keeps it.
      expect(
        (await tab(FakeEventSeed.notRecorded)).recordingStatus,
        RecordingStatus.recorded,
      );
      expect(
        store.find(FakeEventSeed.notRecorded)?.recordingStatus,
        RecordingStatus.recorded,
      );
    });

    test('refuses a participant who already has a record', () async {
      final before = await tab(FakeEventSeed.recorded);
      final withRecord = before.participants.firstWhere(
        (row) => row.record != null,
      );

      await expectLater(
        source.createCorrection(
          eventId: FakeEventSeed.recorded,
          body: request(withRecord.person.userId),
        ),
        refusal('ATTENDANCE_RECORD_ALREADY_EXISTS'),
      );
    });
  });

  group('removing a record', () {
    test('removes the record and keeps the correction entry', () async {
      final before = await tab(FakeEventSeed.recorded);
      final withRecord = before.participants.firstWhere(
        (row) => row.record != null && row.corrections.isEmpty,
      );

      final after = await source.createCorrection(
        eventId: FakeEventSeed.recorded,
        body: request(
          withRecord.person.userId,
          action: AdminAttendanceCorrectionRequestAction.remove,
        ),
      );

      final row = after.participants.firstWhere(
        (row) => row.person.userId == withRecord.person.userId,
      );
      expect(row.record, isNull);
      expect(
        row.corrections.single.action,
        AdminAttendanceCorrectionEntryAction.remove,
      );
      expect(after.participantRecordsCount, before.participantRecordsCount - 1);
    });

    test(
      'removing the last participant record makes it "not recorded"',
      () async {
        final before = await tab(FakeEventSeed.oneRecord);
        expect(before.recordingStatus, RecordingStatus.recorded);
        final only = before.participants.firstWhere(
          (row) => row.record != null,
        );

        final after = await source.createCorrection(
          eventId: FakeEventSeed.oneRecord,
          body: request(
            only.person.userId,
            action: AdminAttendanceCorrectionRequestAction.remove,
          ),
        );

        expect(after.recordingStatus, RecordingStatus.notRecorded);
        expect(after.participantRecordsCount, 0);
        // The Organizer's automatic record stays.
        expect(after.author.record, isNotNull);
        expect(after.author.locked, AdminAttendanceAuthorRowLocked.true2);
      },
    );

    test('refuses a participant who has no record', () async {
      final before = await tab(FakeEventSeed.notRecorded);

      await expectLater(
        source.createCorrection(
          eventId: FakeEventSeed.notRecorded,
          body: request(
            before.participants.first.person.userId,
            action: AdminAttendanceCorrectionRequestAction.remove,
          ),
        ),
        refusal('ATTENDANCE_RECORD_NOT_FOUND'),
      );
    });
  });

  group('refusals', () {
    test('inside the window is ATTENDANCE_CORRECTION_WINDOW_OPEN', () async {
      final before = await tab(FakeEventSeed.insideWindow);

      await expectLater(
        source.createCorrection(
          eventId: FakeEventSeed.insideWindow,
          body: request(before.participants.last.person.userId),
        ),
        refusal('ATTENDANCE_CORRECTION_WINDOW_OPEN'),
      );
    });

    test('the Organizer is ATTENDANCE_AUTHOR_RECORD_LOCKED', () async {
      await expectLater(
        source.createCorrection(
          eventId: FakeEventSeed.notRecorded,
          body: request(FakeEventSeed.aigerim.id),
        ),
        refusal('ATTENDANCE_AUTHOR_RECORD_LOCKED'),
      );
    });

    test(
      'a person who never joined is ATTENDANCE_USER_NOT_PARTICIPANT',
      () async {
        await expectLater(
          source.createCorrection(
            eventId: FakeEventSeed.notRecorded,
            body: request('99999999-0000-4000-8000-000000000001'),
          ),
          refusal('ATTENDANCE_USER_NOT_PARTICIPANT'),
        );
      },
    );

    test('no reason is ATTENDANCE_CORRECTION_REASON_REQUIRED', () async {
      final before = await tab(FakeEventSeed.notRecorded);

      await expectLater(
        source.createCorrection(
          eventId: FakeEventSeed.notRecorded,
          body: request(before.participants.first.person.userId, reason: ' '),
        ),
        refusal('ATTENDANCE_CORRECTION_REASON_REQUIRED'),
      );
    });

    test('a case that does not match is ADMIN_CASE_LINK_INVALID', () async {
      final before = await tab(FakeEventSeed.notRecorded);

      await expectLater(
        source.createCorrection(
          eventId: FakeEventSeed.notRecorded,
          body: request(
            before.participants.first.person.userId,
            caseId: FakeEventSeed.invalidCaseId,
          ),
        ),
        refusal('ADMIN_CASE_LINK_INVALID'),
      );
    });

    test('a cancelled event is ATTENDANCE_NOT_AVAILABLE', () async {
      await expectLater(
        source.createCorrection(
          eventId: FakeEventSeed.cancelled,
          body: request('x'),
        ),
        refusal('ATTENDANCE_NOT_AVAILABLE'),
      );
    });

    test('a missing event is EVENT_NOT_FOUND', () async {
      await expectLater(
        source.createCorrection(eventId: 'missing', body: request('x')),
        refusal('EVENT_NOT_FOUND'),
      );
    });

    test('Support and nobody are FORBIDDEN', () async {
      when(() => session.currentStaff).thenReturn(
        const AdminCurrentStaff(
          userId: 'staff-2',
          email: 's@example.test',
          displayName: 'S',
          role: AdminStaffRole.support,
        ),
      );
      await expectLater(
        source.createCorrection(
          eventId: FakeEventSeed.notRecorded,
          body: request('x'),
        ),
        refusal('FORBIDDEN'),
      );
      when(() => session.currentStaff).thenReturn(null);
      await expectLater(
        source.createCorrection(
          eventId: FakeEventSeed.notRecorded,
          body: request('x'),
        ),
        refusal('FORBIDDEN'),
      );
    });
  });
}
