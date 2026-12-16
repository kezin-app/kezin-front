import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/triage_case_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../helpers/case_fixtures.dart';

class _MockRepository extends Mock implements CaseRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-1',
  email: 'm@example.test',
  displayName: 'M',
  role: role,
);

void main() {
  late _MockRepository repository;
  late _MockSession session;
  late TriageCaseUseCase useCase;

  setUpAll(() => registerFallbackValue(ReportSeverity.s1));

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    useCase = TriageCaseUseCase(repository, session);
    when(
      () => repository.triageCase(
        caseId: any(named: 'caseId'),
        severity: any(named: 'severity'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async => Right(caseDetail()));
  });

  for (final role in [
    AdminStaffRole.moderator,
    AdminStaffRole.admin,
    AdminStaffRole.superAdmin,
  ]) {
    test('${role.name} sets the severity with a trimmed note', () async {
      when(() => session.currentStaff).thenReturn(_staff(role));

      final result = await useCase(
        const TriageCaseParams(
          caseId: 'case-1',
          severity: ReportSeverity.s3,
          note: '  Looks like a repeat.  ',
        ),
      );

      expect(result.isRight(), isTrue);
      verify(
        () => repository.triageCase(
          caseId: 'case-1',
          severity: ReportSeverity.s3,
          note: 'Looks like a repeat.',
        ),
      ).called(1);
    });
  }

  test('a blank note is sent as null', () async {
    when(() => session.currentStaff)
        .thenReturn(_staff(AdminStaffRole.moderator));

    await useCase(
      const TriageCaseParams(
        caseId: 'case-1',
        severity: ReportSeverity.s2,
        note: '   ',
      ),
    );

    verify(
      () => repository.triageCase(
        caseId: 'case-1',
        severity: ReportSeverity.s2,
        note: null,
      ),
    ).called(1);
  });

  test('a note over the limit is cut to the limit', () async {
    when(() => session.currentStaff)
        .thenReturn(_staff(AdminStaffRole.moderator));

    await useCase(
      TriageCaseParams(
        caseId: 'case-1',
        severity: ReportSeverity.s2,
        note: 'a' * 1200,
      ),
    );

    verify(
      () => repository.triageCase(
        caseId: 'case-1',
        severity: ReportSeverity.s2,
        note: 'a' * TriageCaseUseCase.noteMaxLength,
      ),
    ).called(1);
  });

  test('support fails as forbidden without a request', () async {
    when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.support));

    final result = await useCase(
      const TriageCaseParams(caseId: 'case-1', severity: ReportSeverity.s1),
    );

    final failure = result.swap().getOrElse(() => throw StateError('passed'));
    expect(failure.isForbidden, isTrue);
    expect(failure, isA<AdminApiFailure>());
    verifyNever(
      () => repository.triageCase(
        caseId: any(named: 'caseId'),
        severity: any(named: 'severity'),
        note: any(named: 'note'),
      ),
    );
  });

  test('nobody signed in is unauthorized without a request', () async {
    when(() => session.currentStaff).thenReturn(null);

    final result = await useCase(
      const TriageCaseParams(caseId: 'case-1', severity: ReportSeverity.s1),
    );

    expect(
      result.swap().getOrElse(() => throw StateError('passed')),
      isA<UnauthorizedFailure>(),
    );
  });

  test('a repository failure comes back as it is', () async {
    when(() => session.currentStaff)
        .thenReturn(_staff(AdminStaffRole.moderator));
    const failure = AdminApiFailure(
      source: 'test',
      statusCode: 409,
      errorCode: 'ADMIN_REPORT_CASE_CLOSED',
      details: FailureDetails(statusCode: 409),
    );
    when(
      () => repository.triageCase(
        caseId: any(named: 'caseId'),
        severity: any(named: 'severity'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async => const Left(failure));

    final result = await useCase(
      const TriageCaseParams(caseId: 'case-1', severity: ReportSeverity.s4),
    );

    expect(result, const Left<Failure, Object>(failure));
  });
}
