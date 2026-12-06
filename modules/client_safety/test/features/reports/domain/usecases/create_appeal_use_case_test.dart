import 'package:client_safety/src/common/evidence/domain/repositories/evidence_repository.dart';
import 'package:client_safety/src/features/reports/domain/entities/appeal_draft.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_receipt.dart';
import 'package:client_safety/src/features/reports/domain/repositories/reports_repository.dart';
import 'package:client_safety/src/features/reports/domain/usecases/create_appeal_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _Reports extends Mock implements ReportsRepository {}

class _Evidence extends Mock implements EvidenceRepository {}

const _file = AppPickedFile(
  bytes: [1],
  filename: 'a.png',
  sourcePath: '/a.png',
  contentType: 'image/png',
);

AppealDraft _draft() => const AppealDraft(
  subject: AppealSubject.moderationDecision,
  subjectId: 'd-1',
  idempotencyKey: 'k-1',
  evidence: [_file],
);

void main() {
  late _Reports reports;
  late _Evidence evidence;
  late CreateAppealUseCase appeal;

  setUpAll(() {
    registerFallbackValue(_draft());
    registerFallbackValue(_file);
  });

  setUp(() {
    reports = _Reports();
    evidence = _Evidence();
    appeal = CreateAppealUseCase(reports, evidence);
  });

  test(
    'uploads the screenshots, then sends their ids with the appeal',
    () async {
      final receipt = ReportReceipt(
        caseId: 'c-1',
        caseNumber: 'KZ-1',
        dueAt: DateTime(2026, 12, 22),
        isExisting: false,
      );
      when(
        () => evidence.upload(_file),
      ).thenAnswer((_) async => const Right('m-1'));
      when(
        () => reports.createAppeal(any(), any()),
      ).thenAnswer((_) async => Right(receipt));

      final result = await appeal(_draft());

      expect(result, Right<Failure, ReportReceipt>(receipt));
      verify(() => reports.createAppeal(_draft(), ['m-1'])).called(1);
    },
  );

  test('a failed upload stops the appeal', () async {
    const failure = NoConnectionFailure(source: 'test');
    when(
      () => evidence.upload(_file),
    ).thenAnswer((_) async => const Left(failure));

    final result = await appeal(_draft());

    expect(result, const Left<Failure, ReportReceipt>(failure));
    verifyNever(() => reports.createAppeal(any(), any()));
  });
}
