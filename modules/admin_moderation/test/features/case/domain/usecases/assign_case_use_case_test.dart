import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/assign_case_use_case.dart';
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
  late AssignCaseUseCase useCase;

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    useCase = AssignCaseUseCase(repository, session);
    when(
      () => repository.assignCase(
        caseId: any(named: 'caseId'),
        assigneeStaffId: any(named: 'assigneeStaffId'),
      ),
    ).thenAnswer((_) async => Right(caseDetail()));
  });

  test('"me" is resolved from the signed-in staff member', () async {
    when(() => session.currentStaff)
        .thenReturn(_staff(AdminStaffRole.moderator));

    final result = await useCase(
      const AssignCaseParams(caseId: 'case-1', assignee: CaseAssigneeMe()),
    );

    expect(result.isRight(), isTrue);
    verify(
      () => repository.assignCase(caseId: 'case-1', assigneeStaffId: 'staff-1'),
    ).called(1);
  });

  test('another staff member is sent by id', () async {
    when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.admin));

    await useCase(
      const AssignCaseParams(
        caseId: 'case-1',
        assignee: CaseAssigneeStaff('staff-9'),
      ),
    );

    verify(
      () => repository.assignCase(caseId: 'case-1', assigneeStaffId: 'staff-9'),
    ).called(1);
  });

  test('nobody unassigns with a null assignee', () async {
    when(() => session.currentStaff).thenReturn(
      _staff(AdminStaffRole.superAdmin),
    );

    await useCase(
      const AssignCaseParams(caseId: 'case-1', assignee: CaseAssigneeNobody()),
    );

    verify(
      () => repository.assignCase(caseId: 'case-1', assigneeStaffId: null),
    ).called(1);
  });

  test('support is read-only: forbidden and no request', () async {
    when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.support));

    final result = await useCase(
      const AssignCaseParams(caseId: 'case-1', assignee: CaseAssigneeMe()),
    );

    final failure = result.swap().getOrElse(() => throw StateError('passed'));
    expect(failure.details?.statusCode, 403);
    verifyNever(
      () => repository.assignCase(
        caseId: any(named: 'caseId'),
        assigneeStaffId: any(named: 'assigneeStaffId'),
      ),
    );
  });

  test('nobody signed in is unauthorized and sends nothing', () async {
    when(() => session.currentStaff).thenReturn(null);

    final result = await useCase(
      const AssignCaseParams(caseId: 'case-1', assignee: CaseAssigneeMe()),
    );

    expect(
      result.swap().getOrElse(() => throw StateError('passed')),
      isA<UnauthorizedFailure>(),
    );
  });

  test('a failure from the server comes back as it is', () async {
    when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.admin));
    const failure = NoConnectionFailure(source: 'test');
    when(
      () => repository.assignCase(
        caseId: any(named: 'caseId'),
        assigneeStaffId: any(named: 'assigneeStaffId'),
      ),
    ).thenAnswer((_) async => const Left(failure));

    final result = await useCase(
      const AssignCaseParams(caseId: 'case-1', assignee: CaseAssigneeMe()),
    );

    expect(result, const Left<Failure, CaseDetail>(failure));
  });
}
