import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/domain/repositories/attendance_repository.dart';
import 'package:admin_events/src/features/events/domain/usecases/create_attendance_correction_use_case.dart';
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

AttendanceCorrectionRequest _request({
  AttendanceCorrectionAction action = AttendanceCorrectionAction.add,
  String reason = '  The Organizer confirmed by message.  ',
  String? caseId,
}) => AttendanceCorrectionRequest(
  eventId: 'event-1',
  userId: 'user-1',
  action: action,
  reason: reason,
  caseId: caseId,
);

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : null,
  (_) => null,
);

void main() {
  late _MockAttendance attendance;
  late _MockSession session;

  setUpAll(() => registerFallbackValue(_request()));

  setUp(() {
    attendance = _MockAttendance();
    session = _MockSession();
    when(() => session.currentStaff)
        .thenReturn(_staff(AdminStaffRole.moderator));
    when(() => attendance.createCorrection(any())).thenAnswer(
      (_) async =>
          Right(eventAttendance(status: EventRecordingStatus.recorded)),
    );
  });

  CreateAttendanceCorrectionUseCase useCase() =>
      CreateAttendanceCorrectionUseCase(attendance, session);

  AttendanceCorrectionRequest sent() =>
      verify(() => attendance.createCorrection(captureAny())).captured.single
          as AttendanceCorrectionRequest;

  for (final role in [
    AdminStaffRole.moderator,
    AdminStaffRole.admin,
    AdminStaffRole.superAdmin,
  ]) {
    test('${role.name} saves a correction with the trimmed reason', () async {
      when(() => session.currentStaff).thenReturn(_staff(role));

      final result = await useCase()(_request(caseId: 'case-9'));

      expect(result.isRight(), isTrue);
      final request = sent();
      expect(request.reason, 'The Organizer confirmed by message.');
      expect(request.caseId, 'case-9');
      expect(request.userId, 'user-1');
      expect(request.action, AttendanceCorrectionAction.add);
    });
  }

  test('removing a record sends the remove action', () async {
    await useCase()(_request(action: AttendanceCorrectionAction.remove));

    expect(sent().action, AttendanceCorrectionAction.remove);
  });

  test('a blank case link is not sent', () async {
    await useCase()(_request(caseId: '  '));

    expect(sent().caseId, isNull);
  });

  test('the result is the tab the server answered with', () async {
    final result = await useCase()(_request());

    expect(
      result.fold((_) => null, (tab) => tab.recordingStatus),
      EventRecordingStatus.recorded,
    );
  });

  test('Support is forbidden with no request', () async {
    when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.support));

    final result = await useCase()(_request());

    expect(_code(result), 'FORBIDDEN');
    verifyNever(() => attendance.createCorrection(any()));
  });

  test('nobody signed in is unauthorized with no request', () async {
    when(() => session.currentStaff).thenReturn(null);

    final result = await useCase()(_request());

    expect(result.isLeft(), isTrue);
    verifyNever(() => attendance.createCorrection(any()));
  });

  test('an empty reason is refused before any request', () async {
    for (final reason in ['', '   ']) {
      final result = await useCase()(_request(reason: reason));

      expect(_code(result), 'ATTENDANCE_CORRECTION_REASON_REQUIRED');
    }
    verifyNever(() => attendance.createCorrection(any()));
  });

  test('a reason outside 5 to 500 characters is refused', () async {
    for (final reason in ['abcd', 'a' * 501]) {
      final result = await useCase()(_request(reason: reason));

      expect(_code(result), 'VALIDATION_ERROR');
    }
    verifyNever(() => attendance.createCorrection(any()));
  });

  test('a reason of 5 and of 500 characters is sent', () async {
    await useCase()(_request(reason: 'abcde'));
    await useCase()(_request(reason: 'a' * 500));

    verify(() => attendance.createCorrection(any())).called(2);
  });

  test('a refusal of the server comes back as it is', () async {
    const failure = AdminApiFailure(
      source: 'test',
      statusCode: 409,
      errorCode: 'ATTENDANCE_CORRECTION_WINDOW_OPEN',
      details: FailureDetails(statusCode: 409),
    );
    when(
      () => attendance.createCorrection(any()),
    ).thenAnswer((_) async => const Left(failure));

    final result = await useCase()(_request());

    expect(result, const Left<Failure, EventAttendance>(failure));
  });
}
