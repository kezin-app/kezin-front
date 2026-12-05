import 'package:client_attendance/src/common/domain/entities/scan_result.dart';
import 'package:client_attendance/src/common/domain/failures/attendance_failure.dart';
import 'package:client_attendance/src/common/domain/repositories/attendance_repository.dart';
import 'package:client_attendance/src/common/domain/services/id_generator.dart';
import 'package:client_attendance/src/features/scanner/domain/usecases/join_and_check_in_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockRepository extends Mock implements AttendanceRepository {}

class _MockGate extends Mock implements BeforeFirstJoinGate {}

class _MockIds extends Mock implements IdGenerator {}

void main() {
  late _MockRepository repository;
  late _MockGate gate;
  late JoinAndCheckInUseCase useCase;
  late JoinAndCheckInParams params;

  setUp(() {
    repository = _MockRepository();
    gate = _MockGate();
    final ids = _MockIds();
    when(ids.newId).thenReturn(const Right('key-1'));
    useCase = JoinAndCheckInUseCase(repository, ids);
    params = JoinAndCheckInParams(
      eventId: 'event-1',
      token: 'token-0123456789abcdef',
      gate: gate,
    );
  });

  void answerGate(Either<Failure, bool> answer) =>
      when(() => gate.ensure(AcknowledgmentKind.participant)).thenAnswer(
        (_) async => answer,
      );

  Future<Either<Failure, ScanResult>> submitted() => repository.submitScan(
    'event-1',
    token: 'token-0123456789abcdef',
    joinAndCheckIn: true,
    idempotencyKey: 'key-1',
  );

  test('joins and checks in with one key after the gate', () async {
    answerGate(const Right(true));
    when(submitted).thenAnswer(
      (_) async => const Right(ScanResult(ScanOutcome.joinedAndCheckedIn)),
    );

    final result = await useCase(params);

    expect(
      result,
      const Right<Failure, ScanResult>(
        ScanResult(ScanOutcome.joinedAndCheckedIn),
      ),
    );
    verifyInOrder([
      () => gate.ensure(AcknowledgmentKind.participant),
      submitted,
    ]);
  });

  test('a user who backs out of the gate sends nothing', () async {
    answerGate(const Right(false));

    final result = await useCase(params);

    expect(
      result,
      const Right<Failure, ScanResult>(ScanResult(ScanOutcome.joinDeclined)),
    );
    verifyNever(submitted);
  });

  test('a gate that cannot be read is the result and sends nothing', () async {
    const failure = NoConnectionFailure(source: 'test');
    answerGate(const Left(failure));

    expect(await useCase(params), const Left<Failure, ScanResult>(failure));
    verifyNever(submitted);
  });

  test('a refusal of the server is the result', () async {
    const failure = AttendanceFailure(
      reason: AttendanceFailureReason.scanJoinEventStarted,
      source: 'test',
    );
    answerGate(const Right(true));
    when(submitted).thenAnswer((_) async => const Left(failure));

    expect(await useCase(params), const Left<Failure, ScanResult>(failure));
  });
}
