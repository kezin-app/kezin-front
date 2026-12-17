import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_case_use_case.dart';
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
  late GetCaseUseCase useCase;

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    useCase = GetCaseUseCase(repository, session);
    when(
      () => repository.getCase('case-1'),
    ).thenAnswer((_) async => Right(caseDetail()));
    when(() => repository.listAssignableStaff()).thenAnswer(
      (_) async => const Right([
        moderatorRef,
        ReportStaffRef(userId: 'staff-admin', displayName: 'Admin'),
      ]),
    );
  });

  test(
    'a moderator gets the case, can assign and gets the other staff',
    () async {
      when(() => session.currentStaff).thenReturn(
        _staff(AdminStaffRole.moderator),
      );

      final result = await useCase(const GetCaseParams('case-1'));

      final opened = result.getOrElse(() => throw StateError('failed'));
      expect(opened.canAssign, isTrue);
      expect(opened.canTriage, isTrue);
      expect(opened.detail.caseId, 'case-1');
      // The signed-in member is not offered as "another" staff member.
      expect(opened.assignableStaff.map((s) => s.userId), ['staff-admin']);
    },
  );

  test(
    'support reads only: no assignment and no staff list is asked',
    () async {
      when(() => session.currentStaff)
          .thenReturn(_staff(AdminStaffRole.support));

      final opened = (await useCase(const GetCaseParams('case-1'))).getOrElse(
        () => throw StateError('failed'),
      );

      expect(opened.canAssign, isFalse);

      expect(opened.canTriage, isFalse);
      expect(opened.assignableStaff, isEmpty);
      verifyNever(() => repository.listAssignableStaff());
    },
  );

  test('without a signed-in member nothing can be assigned', () async {
    when(() => session.currentStaff).thenReturn(null);

    final opened = (await useCase(const GetCaseParams('case-1'))).getOrElse(
      () => throw StateError('failed'),
    );

    expect(opened.canAssign, isFalse);

    expect(opened.canTriage, isFalse);
  });

  test('a staff list that fails leaves the case open', () async {
    when(() => session.currentStaff).thenReturn(
      _staff(AdminStaffRole.admin),
    );
    when(() => repository.listAssignableStaff()).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 'test')),
    );

    final opened = (await useCase(const GetCaseParams('case-1'))).getOrElse(
      () => throw StateError('failed'),
    );

    expect(opened.canAssign, isTrue);

    expect(opened.canTriage, isTrue);
    expect(opened.assignableStaff, isEmpty);
  });

  test('a failed case comes back as the failure', () async {
    when(() => session.currentStaff).thenReturn(
      _staff(AdminStaffRole.moderator),
    );
    const failure = NoConnectionFailure(source: 'test');
    when(
      () => repository.getCase('case-1'),
    ).thenAnswer((_) async => const Left(failure));

    final result = await useCase(const GetCaseParams('case-1'));

    expect(result, const Left<Failure, dynamic>(failure));
    verifyNever(() => repository.listAssignableStaff());
  });
}
