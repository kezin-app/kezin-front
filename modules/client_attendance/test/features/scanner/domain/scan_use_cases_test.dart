import 'package:client_attendance/src/common/domain/entities/pending_scan.dart';
import 'package:client_attendance/src/common/domain/entities/scan_result.dart';
import 'package:client_attendance/src/common/domain/failures/attendance_failure.dart';
import 'package:client_attendance/src/common/domain/repositories/attendance_repository.dart';
import 'package:client_attendance/src/common/domain/repositories/pending_scan_repository.dart';
import 'package:client_attendance/src/common/domain/services/id_generator.dart';
import 'package:client_attendance/src/features/scanner/domain/usecases/flush_pending_scans_use_case.dart';
import 'package:client_attendance/src/features/scanner/domain/usecases/submit_scan_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements AttendanceRepository {}

class _MockQueue extends Mock implements PendingScanRepository {}

class _MockIds extends Mock implements IdGenerator {}

PendingScan _scan(String id, {Duration age = Duration.zero}) => PendingScan(
  id: id,
  eventId: 'event-1',
  token: 'token-0123456789abcdef',
  joinAndCheckIn: false,
  scannedAt: DateTime.now().toUtc().subtract(age),
);

const _offline = NoConnectionFailure(source: 'test');
const _expired = AttendanceFailure(
  reason: AttendanceFailureReason.qrExpired,
  source: 'test',
);
const _busy = AttendanceFailure(
  reason: AttendanceFailureReason.inProgress,
  source: 'test',
);

void main() {
  late _MockRepository repository;
  late _MockQueue queue;

  setUpAll(() => registerFallbackValue(_scan('fallback')));

  setUp(() {
    repository = _MockRepository();
    queue = _MockQueue();
    when(() => queue.add(any(), any()))
        .thenAnswer((_) async => const Right(unit));
    when(() => queue.remove(any(), any()))
        .thenAnswer((_) async => const Right(unit));
  });

  void answerSubmit(Either<Failure, ScanResult> answer) => when(
    () => repository.submitScan(
      any(),
      token: any(named: 'token'),
      joinAndCheckIn: any(named: 'joinAndCheckIn'),
      idempotencyKey: any(named: 'idempotencyKey'),
    ),
  ).thenAnswer((_) async => answer);

  group('SubmitScanUseCase', () {
    late SubmitScanUseCase useCase;
    late _MockIds ids;
    const params = SubmitScanParams(
      userId: 'user-1',
      eventId: 'event-1',
      token: 'token-0123456789abcdef',
    );

    setUp(() {
      ids = _MockIds();
      when(ids.newId).thenReturn(const Right('scan-1'));
      useCase = SubmitScanUseCase(repository, queue, ids);
    });

    test('sends the scan with its id as the idempotency key', () async {
      answerSubmit(const Right(ScanResult(ScanOutcome.checkedIn)));

      final result = await useCase(params);

      expect(
        result,
        const Right<Failure, ScanResult>(ScanResult(ScanOutcome.checkedIn)),
      );
      verify(
        () => repository.submitScan(
          'event-1',
          token: 'token-0123456789abcdef',
          joinAndCheckIn: false,
          idempotencyKey: 'scan-1',
        ),
      ).called(1);
      verifyNever(() => queue.add(any(), any()));
    });

    test('queues the scan when there is no connection', () async {
      answerSubmit(const Left(_offline));

      final result = await useCase(params);

      expect(
        result,
        const Right<Failure, ScanResult>(ScanResult(ScanOutcome.queued)),
      );
      final queued =
          verify(() => queue.add('user-1', captureAny())).captured.single
              as PendingScan;
      expect(queued.id, 'scan-1');
      expect(queued.eventId, 'event-1');
    });

    test('a refusal is the result and nothing is queued', () async {
      answerSubmit(const Left(_expired));

      expect(await useCase(params), const Left<Failure, ScanResult>(_expired));
      verifyNever(() => queue.add(any(), any()));
    });

    test('no scan id is a failure and nothing is sent', () async {
      when(ids.newId).thenReturn(
        const Left<Failure, String>(UnknownFailure(source: 'test')),
      );

      expect((await useCase(params)).isLeft(), isTrue);
      verifyNever(
        () => repository.submitScan(
          any(),
          token: any(named: 'token'),
          joinAndCheckIn: any(named: 'joinAndCheckIn'),
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      );
    });

    test('a queue that cannot be written is a failure', () async {
      answerSubmit(const Left(_offline));
      when(
        () => queue.add(any(), any()),
      ).thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));

      expect((await useCase(params)).isLeft(), isTrue);
    });
  });

  group('FlushPendingScansUseCase', () {
    late FlushPendingScansUseCase useCase;
    const params = FlushPendingScansParams('user-1');

    setUp(() => useCase = FlushPendingScansUseCase(repository, queue));

    test(
      'sends each scan with its own id and removes what was taken',
      () async {
        when(() => queue.list('user-1')).thenAnswer(
          (_) async => Right([_scan('a'), _scan('b')]),
        );
        answerSubmit(const Right(ScanResult(ScanOutcome.alreadyRecorded)));

        final result = await useCase(params);

        expect(result, const Right<Failure, int>(2));
        verify(() => queue.remove('user-1', 'a')).called(1);
        verify(() => queue.remove('user-1', 'b')).called(1);
      },
    );

    test(
      'a refused scan leaves the queue, a lost connection stops the run',
      () async {
        when(() => queue.list('user-1')).thenAnswer(
          (_) async => Right([_scan('a'), _scan('b'), _scan('c')]),
        );
        var calls = 0;
        when(
          () => repository.submitScan(
            any(),
            token: any(named: 'token'),
            joinAndCheckIn: any(named: 'joinAndCheckIn'),
            idempotencyKey: any(named: 'idempotencyKey'),
          ),
        ).thenAnswer((_) async {
          calls++;
          return calls == 1 ? const Left(_expired) : const Left(_offline);
        });

        final result = await useCase(params);

        expect(result, const Right<Failure, int>(1));
        verify(() => queue.remove('user-1', 'a')).called(1);
        verifyNever(() => queue.remove('user-1', 'b'));
        verifyNever(() => queue.remove('user-1', 'c'));
      },
    );

    test('a first try that still runs keeps the scan', () async {
      when(() => queue.list('user-1'))
          .thenAnswer((_) async => Right([_scan('a')]));
      answerSubmit(const Left(_busy));

      expect(await useCase(params), const Right<Failure, int>(0));
      verifyNever(() => queue.remove(any(), any()));
    });

    test('an unreadable queue is a failure', () async {
      when(
        () => queue.list('user-1'),
      ).thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));

      expect((await useCase(params)).isLeft(), isTrue);
    });

    test('a scan older than 48 h is dropped without sending', () async {
      when(() => queue.list('user-1')).thenAnswer(
        (_) async => Right([_scan('old', age: const Duration(hours: 49))]),
      );

      expect(await useCase(params), const Right<Failure, int>(1));
      verify(() => queue.remove('user-1', 'old')).called(1);
      verifyNever(
        () => repository.submitScan(
          any(),
          token: any(named: 'token'),
          joinAndCheckIn: any(named: 'joinAndCheckIn'),
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      );
    });
  });
}
