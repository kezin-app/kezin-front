import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/domain/repositories/attendance_repository.dart';
import 'package:admin_events/src/features/events/domain/usecases/get_event_attendance_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/event_fixtures.dart';

class _MockAttendance extends Mock implements AttendanceRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-1',
  email: 'm@example.test',
  displayName: 'M',
  role: role,
);

void main() {
  late _MockAttendance attendance;
  late _MockSession session;

  setUp(() {
    attendance = _MockAttendance();
    session = _MockSession();
    when(() => session.currentStaff)
        .thenReturn(_staff(AdminStaffRole.moderator));
    when(
      () => attendance.get('event-1'),
    ).thenAnswer((_) async => Right(eventAttendance()));
  });

  EventAttendance? read(Either<Failure, EventAttendance> result) =>
      result.fold((_) => null, (value) => value);

  test('a moderator gets the tab as the server sent it', () async {
    final result = await GetEventAttendanceUseCase(attendance, session)(
      'event-1',
    );

    expect(read(result)?.editable, isTrue);
    expect(read(result)?.readOnlyReason, isNull);
  });

  for (final role in [AdminStaffRole.admin, AdminStaffRole.superAdmin]) {
    test('${role.name} may correct an editable tab', () async {
      when(() => session.currentStaff).thenReturn(_staff(role));

      final result = await GetEventAttendanceUseCase(attendance, session)(
        'event-1',
      );

      expect(read(result)?.editable, isTrue);
    });
  }

  test('Support reads only, whatever the server said', () async {
    when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.support));

    final result = await GetEventAttendanceUseCase(attendance, session)(
      'event-1',
    );

    expect(read(result)?.editable, isFalse);
    expect(read(result)?.readOnlyReason, AttendanceReadOnlyReason.roleReadOnly);
    expect(read(result)?.participants, hasLength(2));
  });

  test('nobody signed in reads only', () async {
    when(() => session.currentStaff).thenReturn(null);

    final result = await GetEventAttendanceUseCase(attendance, session)(
      'event-1',
    );

    expect(read(result)?.editable, isFalse);
  });

  test(
    'the window of the server is kept: inside it the tab is read-only',
    () async {
      when(() => attendance.get('event-1')).thenAnswer(
        (_) async => Right(
          eventAttendance(
            editable: false,
            readOnlyReason: AttendanceReadOnlyReason.insideWindow,
          ),
        ),
      );

      final result = await GetEventAttendanceUseCase(attendance, session)(
        'event-1',
      );

      expect(read(result)?.editable, isFalse);
      expect(
        read(result)?.readOnlyReason,
        AttendanceReadOnlyReason.insideWindow,
      );
    },
  );

  test('a cancelled event comes back as ATTENDANCE_NOT_AVAILABLE', () async {
    const failure = AdminApiFailure(
      source: 'test',
      statusCode: 409,
      errorCode: 'ATTENDANCE_NOT_AVAILABLE',
      details: FailureDetails(statusCode: 409),
    );
    when(() => attendance.get('event-1'))
        .thenAnswer((_) async => const Left(failure));

    final result = await GetEventAttendanceUseCase(attendance, session)(
      'event-1',
    );

    expect(result, const Left<Failure, EventAttendance>(failure));
  });
}
