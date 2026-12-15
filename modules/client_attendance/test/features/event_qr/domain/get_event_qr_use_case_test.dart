import 'package:client_attendance/src/common/domain/entities/event_check_in_code.dart';
import 'package:client_attendance/src/common/domain/entities/organizer_attendance_summary.dart';
import 'package:client_attendance/src/common/domain/failures/attendance_failure.dart';
import 'package:client_attendance/src/common/domain/repositories/attendance_repository.dart';
import 'package:client_attendance/src/common/domain/usecases/tracked_attendance_use_case.dart';
import 'package:client_attendance/src/features/event_qr/domain/usecases/get_event_qr_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements AttendanceRepository {}

void main() {
  final code = EventCheckInCode(
    token: 'token-0123456789abcdef',
    validFrom: DateTime.utc(2026, 12, 6, 2),
    validTo: DateTime.utc(2026, 12, 6, 10),
    state: EventQrState.active,
  );
  final summary = OrganizerAttendanceSummary(
    markedCount: 1,
    totalCount: 10,
    phase: CheckOffPhase.marking,
    recordingStatus: RecordingStatus.pending,
    checkOffOpensAt: DateTime.utc(2026, 12, 6, 3),
    checkOffClosesAt: DateTime.utc(2026, 12, 7, 8),
  );
  const params = AttendanceEventParams('event-1');

  late _MockRepository repository;
  late GetEventQrUseCase useCase;

  setUp(() {
    repository = _MockRepository();
    useCase = GetEventQrUseCase(repository);
  });

  test('returns the code with the counter', () async {
    when(() => repository.getQrCode('event-1')).thenAnswer(
      (_) async => Right(code),
    );
    when(() => repository.getSummary('event-1')).thenAnswer(
      (_) async => Right(summary),
    );

    final view = (await useCase(params)).getOrElse(() => throw StateError('x'));

    expect(view.code, code);
    expect(view.summary, summary);
  });

  test('keeps the code when the counter cannot be read', () async {
    when(() => repository.getQrCode('event-1')).thenAnswer(
      (_) async => Right(code),
    );
    when(() => repository.getSummary('event-1')).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 'test')),
    );

    final view = (await useCase(params)).getOrElse(() => throw StateError('x'));

    expect(view.code, code);
    expect(view.summary, isNull);
  });

  test('a refused code is the result and the counter is not asked', () async {
    const failure = AttendanceFailure(
      reason: AttendanceFailureReason.notOrganizer,
      source: 'test',
    );
    when(() => repository.getQrCode('event-1')).thenAnswer(
      (_) async => const Left(failure),
    );

    final result = await useCase(params);

    expect(result, const Left<Failure, Object>(failure));
    verifyNever(() => repository.getSummary(any()));
  });
}
