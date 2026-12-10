import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_events/src/features/events/data/datasources/attendance_remote_data_source.dart';
import 'package:admin_events/src/features/events/data/repositories/attendance_repository_impl.dart';
import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_events/common/data/fakes/fake_event_seed.dart';
import 'package:admin_test_support/src/admin_events/common/data/fakes/fake_event_store.dart';
import 'package:admin_test_support/src/admin_events/features/events/data/datasources/fake_attendance_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/event_fixtures.dart';

class _MockSource extends Mock implements AttendanceRemoteDataSource {}

void main() {
  setUpAll(() => registerFallbackValue(''));

  test('maps the tab of the recorded event with its corrections', () async {
    final fake = FakeAttendanceRemoteDataSource.withStore(
      FakeEventStore.withClock(() => fixtureNow),
      null,
    );
    final source = _MockSource();
    when(
      () => source.get(any()),
    ).thenAnswer((_) => fake.get(FakeEventSeed.recorded));

    final result = await AttendanceRepositoryImpl(source).get(
      FakeEventSeed.recorded,
    );

    final tab = result.fold<EventAttendance?>((_) => null, (value) => value);
    expect(tab?.recordingStatus, EventRecordingStatus.recorded);
    expect(tab?.participants, hasLength(6));
    final corrected = tab?.participants.firstWhere(
      (row) => row.corrections.isNotEmpty,
    );
    expect(
      corrected?.corrections.single.action,
      AttendanceCorrectionAction.add,
    );
    expect(
      corrected?.corrections.single.actorKind,
      AttendanceActorKind.moderator,
    );
    expect(tab?.authorRecord?.methods, [AttendanceMethod.author]);
    // Nobody is signed in to the fake, so its role reads only.
    expect(tab?.readOnlyReason, AttendanceReadOnlyReason.roleReadOnly);
  });

  test('maps a read-only tab inside the window', () async {
    final fake = FakeAttendanceRemoteDataSource.withStore(
      FakeEventStore.withClock(() => fixtureNow),
      null,
    );
    final source = _MockSource();
    when(
      () => source.get(any()),
    ).thenAnswer((_) => fake.get(FakeEventSeed.insideWindow));

    final result = await AttendanceRepositoryImpl(source).get(
      FakeEventSeed.insideWindow,
    );

    // The window comes first, whatever the role.
    expect(
      result.fold((_) => null, (tab) => tab.readOnlyReason),
      AttendanceReadOnlyReason.insideWindow,
    );
  });

  test('turns ATTENDANCE_NOT_AVAILABLE into a failure with its code', () async {
    final source = _MockSource();
    when(() => source.get(any())).thenThrow(
      fakeAdminApiError(
        path: '/v1/admin/events/x/attendance',
        statusCode: 409,
        errorCode: 'ATTENDANCE_NOT_AVAILABLE',
      ),
    );

    final result = await AttendanceRepositoryImpl(source).get('x');

    expect(
      result.fold(
        (failure) => failure is api.AdminApiFailure ? failure.errorCode : null,
        (_) => null,
      ),
      'ATTENDANCE_NOT_AVAILABLE',
    );
  });
}
