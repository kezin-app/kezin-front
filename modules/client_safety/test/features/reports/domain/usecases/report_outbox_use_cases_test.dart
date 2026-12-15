import 'package:client_safety/src/common/blocking/domain/repositories/user_blocker.dart';
import 'package:client_safety/src/common/evidence/domain/repositories/evidence_repository.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_draft.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_receipt.dart';
import 'package:client_safety/src/features/reports/domain/entities/submit_report_outcome.dart';
import 'package:client_safety/src/features/reports/domain/repositories/pending_reports_store.dart';
import 'package:client_safety/src/features/reports/domain/repositories/reports_repository.dart';
import 'package:client_safety/src/features/reports/domain/usecases/flush_pending_reports_use_case.dart';
import 'package:client_safety/src/features/reports/domain/usecases/submit_report_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _Reports extends Mock implements ReportsRepository {}

class _Evidence extends Mock implements EvidenceRepository {}

class _Pending extends Mock implements PendingReportsStore {}

class _Blocker extends Mock implements UserBlocker {}

ReportDraft _draft(
  String key, {
  List<AppPickedFile> evidence = const [],
  String? alsoBlock,
}) => ReportDraft(
  kind: ReportTargetKind.event,
  targetId: 'e-1',
  categoryCode: 'r3',
  description: 'x' * 20,
  idempotencyKey: key,
  evidence: evidence,
  alsoBlockUserId: alsoBlock,
);

ReportReceipt _receipt(String number) => ReportReceipt(
  caseId: 'c-$number',
  caseNumber: number,
  dueAt: DateTime(2026, 12, 22),
  isExisting: false,
);

Failure _offline() => const NoConnectionFailure(source: 'test');

Failure _refusal(int status) => BackendFailure(
  source: 'test',
  message: 'no',
  details: FailureDetails(statusCode: status),
);

void main() {
  late _Reports reports;
  late _Evidence evidence;
  late _Pending pending;
  late _Blocker blocker;
  late SubmitReportUseCase submit;

  setUpAll(() {
    registerFallbackValue(_draft('fallback'));
    registerFallbackValue(
      const AppPickedFile(
        bytes: [],
        filename: '',
        sourcePath: '',
      ),
    );
  });

  setUp(() {
    reports = _Reports();
    evidence = _Evidence();
    pending = _Pending();
    blocker = _Blocker();
    submit = SubmitReportUseCase(reports, evidence, pending, blocker);
    when(() => blocker.block(any())).thenAnswer((_) async => const Right(unit));
    when(() => pending.add(any())).thenAnswer((_) async => const Right(unit));
    when(
      () => pending.remove(any()),
    ).thenAnswer((_) async => const Right(unit));
  });

  group('SubmitReportUseCase', () {
    test(
      'uploads the screenshots, then creates the case with their ids',
      () async {
        const file = AppPickedFile(
          bytes: [1],
          filename: 'a.png',
          sourcePath: '/a.png',
          contentType: 'image/png',
        );
        when(() => evidence.upload(file))
            .thenAnswer((_) async => const Right('m-1'));
        when(() => reports.create(any(), any())).thenAnswer(
          (_) async => Right(_receipt('KZ-2026-000001')),
        );

        final result = await submit(_draft('k-1', evidence: [file]));

        expect(result.fold((_) => null, (o) => o), isA<ReportDelivered>());
        verify(() => reports.create(any(), ['m-1'])).called(1);
        verifyNever(() => pending.add(any()));
      },
    );

    test('keeps the report on the device without a network', () async {
      when(() => reports.create(any(), any())).thenAnswer(
        (_) async => Left(_offline()),
      );

      final result = await submit(_draft('k-2'));

      expect(
        result.fold((_) => null, (outcome) => outcome),
        isA<ReportQueued>(),
      );
    });

    test('a refusal is an error and is not queued', () async {
      when(() => reports.create(any(), any())).thenAnswer(
        (_) async => Left(_refusal(403)),
      );

      final result = await submit(_draft('k-3'));

      expect(result.isLeft(), isTrue);
      verifyNever(() => pending.add(any()));
    });
  });

  group('Also block this user', () {
    test('blocks the author after the report is received', () async {
      when(() => reports.create(any(), any())).thenAnswer(
        (_) async => Right(_receipt('KZ-2026-000002')),
      );

      final result = await submit(_draft('k-4', alsoBlock: 'u-1'));

      final outcome = result.fold((_) => null, (o) => o);
      expect(
        outcome,
        isA<ReportDelivered>().having((o) => o.blocked, 'blocked', true),
      );
      verify(() => blocker.block('u-1')).called(1);
    });

    test('a failed block does not undo the report', () async {
      when(() => reports.create(any(), any())).thenAnswer(
        (_) async => Right(_receipt('KZ-2026-000003')),
      );
      when(() => blocker.block(any())).thenAnswer(
        (_) async => Left(_refusal(403)),
      );

      final result = await submit(_draft('k-5', alsoBlock: 'u-1'));

      final outcome = result.fold((_) => null, (o) => o);
      expect(
        outcome,
        isA<ReportDelivered>().having((o) => o.blocked, 'blocked', false),
      );
    });

    test('a queued report blocks nobody', () async {
      when(() => reports.create(any(), any())).thenAnswer(
        (_) async => Left(_offline()),
      );

      await submit(_draft('k-6', alsoBlock: 'u-1'));

      verifyNever(() => blocker.block(any()));
    });
  });

  group('FlushPendingReportsUseCase', () {
    test('sends oldest first, removes what the server received', () async {
      when(() => pending.readAll()).thenAnswer(
        (_) async => Right([_draft('k-1'), _draft('k-2')]),
      );
      when(() => reports.create(any(), any())).thenAnswer((invocation) async {
        final draft = invocation.positionalArguments.first as ReportDraft;
        return Right(_receipt(draft.idempotencyKey));
      });

      final result = await FlushPendingReportsUseCase(
        pending,
        submit,
      )(const NoParams());

      expect(
        result.getOrElse(() => []).map((r) => r.caseNumber),
        ['k-1', 'k-2'],
      );
      verify(() => pending.remove('k-1')).called(1);
      verify(() => pending.remove('k-2')).called(1);
    });

    test('stops at the first report that still finds no network', () async {
      when(() => pending.readAll()).thenAnswer(
        (_) async => Right([_draft('k-1'), _draft('k-2')]),
      );
      when(() => reports.create(any(), any())).thenAnswer(
        (_) async => Left(_offline()),
      );

      await FlushPendingReportsUseCase(pending, submit)(const NoParams());

      verify(() => reports.create(any(), any())).called(1);
      verifyNever(() => pending.remove(any()));
    });

    test('drops a final refusal but keeps a signed-out session', () async {
      when(() => pending.readAll()).thenAnswer(
        (_) async => Right([_draft('k-1'), _draft('k-2')]),
      );
      var calls = 0;
      when(() => reports.create(any(), any())).thenAnswer((_) async {
        calls++;
        return Left(calls == 1 ? _refusal(404) : _refusal(401));
      });

      await FlushPendingReportsUseCase(pending, submit)(const NoParams());

      verify(() => pending.remove('k-1')).called(1);
      verifyNever(() => pending.remove('k-2'));
    });
  });
}
