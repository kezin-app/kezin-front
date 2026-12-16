import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/features/case/domain/entities/age_check_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/age_check_resolution.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/age_check_repository.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/resolve_age_check_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../helpers/case_fixtures.dart';

class _MockAgeChecks extends Mock implements AgeCheckRepository {}

class _MockCases extends Mock implements CaseRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-1',
  email: 'm@example.test',
  displayName: 'M',
  role: role,
);

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : null,
  (_) => null,
);

AgeCheckRequest _request({
  AgeCheckResolution resolution = AgeCheckResolution.refuted,
  String? rule = 'R2',
  String? reason = '  The proof was accepted.  ',
  String? evidence = '  ',
}) => AgeCheckRequest(
  caseId: 'case-1',
  actionId: 'action-1',
  resolution: resolution,
  ruleCode: rule,
  reason: reason,
  evidenceRef: evidence,
);

void main() {
  late _MockAgeChecks ageChecks;
  late _MockCases cases;
  late _MockSession session;
  late ResolveAgeCheckUseCase useCase;

  setUpAll(() => registerFallbackValue(_request()));

  setUp(() {
    ageChecks = _MockAgeChecks();
    cases = _MockCases();
    session = _MockSession();
    when(() => session.currentStaff)
        .thenReturn(_staff(AdminStaffRole.moderator));
    when(
      () => ageChecks.resolve(any()),
    ).thenAnswer((_) async => Right(caseAction()));
    when(() => cases.getCase(any()))
        .thenAnswer((_) async => Right(openedCase(caseDetail()).detail));
    useCase = ResolveAgeCheckUseCase(ageChecks, cases, session);
  });

  AgeCheckRequest sent() =>
      verify(() => ageChecks.resolve(captureAny())).captured.single
          as AgeCheckRequest;

  test('both outcomes are sent trimmed, and the case is reloaded', () async {
    for (final resolution in AgeCheckResolution.values) {
      clearInteractions(ageChecks);
      final result = await useCase(_request(resolution: resolution));

      expect(result.isRight(), isTrue);
      final request = sent();
      expect(request.resolution, resolution);
      expect(request.reason, 'The proof was accepted.');
      expect(request.evidenceRef, isNull);
      expect(result.fold((_) => null, (applied) => applied.detail), isNotNull);
    }
  });

  test('Support is forbidden and makes no request', () async {
    when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.support));

    final result = await useCase(_request());

    expect(_code(result), 'FORBIDDEN');
    verifyNever(() => ageChecks.resolve(any()));
  });

  test('nobody signed in is unauthorized', () async {
    when(() => session.currentStaff).thenReturn(null);

    final result = await useCase(_request());

    expect(result.isLeft(), isTrue);
    verifyNever(() => ageChecks.resolve(any()));
  });

  test('a missing or unknown rule and a blank reason are refused', () async {
    for (final request in [
      _request(rule: null),
      _request(rule: 'X1'),
      _request(reason: '   '),
    ]) {
      expect(_code(await useCase(request)), 'ADMIN_REPORT_RULE_REQUIRED');
    }
    verifyNever(() => ageChecks.resolve(any()));
  });

  test(
    'a failure of the server is returned and the case is not read',
    () async {
      when(() => ageChecks.resolve(any())).thenAnswer(
        (_) async => const Left(
          AdminApiFailure(
            source: 'test',
            statusCode: 409,
            errorCode: 'ADMIN_REPORT_AGE_CHECK_NOT_PENDING',
            details: FailureDetails(statusCode: 409),
          ),
        ),
      );

      final result = await useCase(_request());

      expect(_code(result), 'ADMIN_REPORT_AGE_CHECK_NOT_PENDING');
      verifyNever(() => cases.getCase(any()));
    },
  );
}
