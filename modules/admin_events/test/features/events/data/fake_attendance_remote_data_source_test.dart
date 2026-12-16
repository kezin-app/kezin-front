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
  late FakeAttendanceRemoteDataSource source;

  setUp(() {
    session = _MockSession();
    when(() => session.currentStaff).thenReturn(
      const AdminCurrentStaff(
        userId: 'staff-1',
        email: 'm@example.test',
        displayName: 'M',
        role: AdminStaffRole.moderator,
      ),
    );
    source = FakeAttendanceRemoteDataSource.withStore(
      FakeEventStore.withClock(() => fixtureNow),
      session,
    );
  });

  test("the Organizer's automatic record is first and locked", () async {
    final tab = await source.get(FakeEventSeed.notRecorded);

    expect(tab.author.locked, AdminAttendanceAuthorRowLocked.true2);
    expect(tab.author.record?.methods, [AdminAttendanceMethod.author]);
    expect(tab.author.person.displayName, FakeEventSeed.aigerim.name);
  });

  test('every participant is listed, with a record or without', () async {
    final tab = await source.get(FakeEventSeed.insideWindow);

    expect(tab.participants, hasLength(8));
    expect(
      tab.participants.where((row) => row.record != null),
      hasLength(6),
    );
    expect(tab.participantRecordsCount, 6);
    expect(
      tab.participants.first.record?.methods,
      contains(AdminAttendanceMethod.qr),
    );
  });

  test(
    'an event that ended 3 hours ago is read-only inside the window',
    () async {
      final tab = await source.get(FakeEventSeed.insideWindow);

      expect(tab.editable, isFalse);
      expect(
        tab.readOnlyReason,
        AdminAttendanceResponseReadOnlyReason.insideWindow,
      );
      expect(tab.windowClosesAt.isAfter(fixtureNow), isTrue);
    },
  );

  test(
    'an event that ended 30 hours ago is editable for a moderator',
    () async {
      final tab = await source.get(FakeEventSeed.notRecorded);

      expect(tab.editable, isTrue);
      expect(tab.readOnlyReason, isNull);
      expect(tab.recordingStatus, RecordingStatus.notRecorded);
      expect(tab.participantRecordsCount, 0);
    },
  );

  test('Support is read-only for its role after the window', () async {
    when(() => session.currentStaff).thenReturn(
      const AdminCurrentStaff(
        userId: 'staff-2',
        email: 's@example.test',
        displayName: 'S',
        role: AdminStaffRole.support,
      ),
    );

    final tab = await source.get(FakeEventSeed.notRecorded);

    expect(tab.editable, isFalse);
    expect(
      tab.readOnlyReason,
      AdminAttendanceResponseReadOnlyReason.roleReadOnly,
    );
  });

  test(
    'the recorded event shows an earlier correction with its reason',
    () async {
      final tab = await source.get(FakeEventSeed.recorded);

      final corrected = tab.participants.firstWhere(
        (row) => row.corrections.isNotEmpty,
      );
      expect(corrected.record?.methods, [AdminAttendanceMethod.moderator]);
      expect(
        corrected.corrections.single.reason,
        contains('Organizer confirmed'),
      );
      expect(
        corrected.corrections.single.action,
        AdminAttendanceCorrectionEntryAction.add,
      );
    },
  );

  test('the event with one participant record has exactly one', () async {
    final tab = await source.get(FakeEventSeed.oneRecord);

    expect(tab.participantRecordsCount, 1);
    expect(tab.recordingStatus, RecordingStatus.recorded);
  });

  test(
    'a cancelled, hidden or draft event is ATTENDANCE_NOT_AVAILABLE',
    () async {
      for (final id in [
        FakeEventSeed.cancelled,
        FakeEventSeed.hidden,
        FakeEventSeed.draft,
        FakeEventSeed.inReview,
      ]) {
        await expectLater(
          source.get(id),
          throwsA(
            isA<DioException>().having(
              _code,
              'code',
              'ATTENDANCE_NOT_AVAILABLE',
            ),
          ),
          reason: id,
        );
      }
    },
  );

  test('a missing event is EVENT_NOT_FOUND', () async {
    await expectLater(
      source.get('missing'),
      throwsA(isA<DioException>().having(_code, 'code', 'EVENT_NOT_FOUND')),
    );
  });
}
