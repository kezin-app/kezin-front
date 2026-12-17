import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_decision_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/appeal_repository.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/decide_appeal_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../helpers/case_fixtures.dart';

class _MockAppeals extends Mock implements AppealRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-1',
  email: 'm@example.test',
  displayName: 'M',
  role: role,
);

DecideAppealParams _params({
  CaseDetail? detail,
  AppealOutcome outcome = AppealOutcome.upheld,
  String? rule = 'P3',
  String reason = "  The photo is the user's own.  ",
  String? template = 'template-1',
  String text = '  We reversed the decision.  ',
}) => DecideAppealParams(
  detail: detail ?? appealCase(),
  outcome: outcome,
  ruleCode: rule,
  reason: reason,
  templateId: template,
  text: text,
);

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : null,
  (_) => null,
);

void main() {
  late _MockAppeals appeals;
  late _MockSession session;
  late DecideAppealUseCase useCase;

  setUpAll(() {
    registerFallbackValue(
      const AppealDecisionRequest(
        caseId: 'x',
        outcome: AppealOutcome.upheld,
        ruleCode: 'P1',
        reason: 'x',
        templateId: 'x',
        text: 'x',
      ),
    );
  });

  setUp(() {
    appeals = _MockAppeals();
    session = _MockSession();
    useCase = DecideAppealUseCase(appeals, session);
    when(
      () => session.currentStaff,
    ).thenReturn(_staff(AdminStaffRole.moderator));
    when(() => appeals.decideAppeal(any())).thenAnswer(
      (_) async => Right(
        appealCase(
          status: ReportCaseStatus.closed,
          outcome: AppealOutcome.upheld,
        ),
      ),
    );
  });

  AppealDecisionRequest sent() =>
      verify(() => appeals.decideAppeal(captureAny())).captured.single
          as AppealDecisionRequest;

  for (final role in [
    AdminStaffRole.moderator,
    AdminStaffRole.admin,
    AdminStaffRole.superAdmin,
  ]) {
    test('${role.name} sends the decision with trimmed texts', () async {
      when(() => session.currentStaff).thenReturn(_staff(role));

      final result = await useCase(_params());

      expect(result.isRight(), isTrue);
      final request = sent();
      expect(request.caseId, 'appeal-1');
      expect(request.outcome, AppealOutcome.upheld);
      expect(request.ruleCode, 'P3');
      expect(request.reason, "The photo is the user's own.");
      expect(request.templateId, 'template-1');
      expect(request.text, 'We reversed the decision.');
    });
  }

  test('a rejected appeal is sent as rejected', () async {
    await useCase(_params(outcome: AppealOutcome.rejected));

    expect(sent().outcome, AppealOutcome.rejected);
  });

  test('Support is forbidden and nothing is sent', () async {
    when(
      () => session.currentStaff,
    ).thenReturn(_staff(AdminStaffRole.support));

    final result = await useCase(_params());

    expect(_code(result), 'FORBIDDEN');
    verifyNever(() => appeals.decideAppeal(any()));
  });

  test('nobody signed in is unauthorized and nothing is sent', () async {
    when(() => session.currentStaff).thenReturn(null);

    final result = await useCase(_params());

    expect(result.fold((f) => f is UnauthorizedFailure, (_) => false), isTrue);
    verifyNever(() => appeals.decideAppeal(any()));
  });

  test('a case that is not an appeal is refused before any request', () async {
    final result = await useCase(_params(detail: caseDetail()));

    expect(_code(result), 'ADMIN_REPORT_NOT_AN_APPEAL');
    verifyNever(() => appeals.decideAppeal(any()));
  });

  test('a decided or closed appeal is refused as closed', () async {
    for (final detail in [
      appealCase(status: ReportCaseStatus.closed),
      appealCase(outcome: AppealOutcome.rejected),
    ]) {
      final result = await useCase(_params(detail: detail));

      expect(
        _code(result),
        detail.status == ReportCaseStatus.closed
            ? 'ADMIN_REPORT_CASE_CLOSED'
            : 'ADMIN_REPORT_NOT_AN_APPEAL',
      );
    }
    verifyNever(() => appeals.decideAppeal(any()));
  });

  test('a missing rule or reason is refused as rule required', () async {
    expect(
      _code(await useCase(_params(rule: null))),
      'ADMIN_REPORT_RULE_REQUIRED',
    );
    expect(
      _code(await useCase(_params(reason: '   '))),
      'ADMIN_REPORT_RULE_REQUIRED',
    );
    verifyNever(() => appeals.decideAppeal(any()));
  });

  test('a missing template is refused as template not found', () async {
    expect(
      _code(await useCase(_params(template: null))),
      'ADMIN_REPORT_TEMPLATE_NOT_FOUND',
    );
    verifyNever(() => appeals.decideAppeal(any()));
  });

  test('an empty or unfinished text is refused as invalid', () async {
    expect(_code(await useCase(_params(text: ' '))), 'VALIDATION_ERROR');
    expect(
      _code(await useCase(_params(text: 'Dear {name}'))),
      'VALIDATION_ERROR',
    );
    verifyNever(() => appeals.decideAppeal(any()));
  });

  test('a failure of the server comes back as it is', () async {
    when(() => appeals.decideAppeal(any())).thenAnswer(
      (_) async => Left(
        AdminApiFailure(
          source: 'test',
          statusCode: 409,
          errorCode: 'ADMIN_REPORT_APPEAL_PAUSE_ACTIVE',
          retryAt: DateTime.utc(2026, 11, 28, 10),
          details: const FailureDetails(statusCode: 409),
        ),
      ),
    );

    final result = await useCase(_params());

    expect(_code(result), 'ADMIN_REPORT_APPEAL_PAUSE_ACTIVE');
    expect(
      result.fold((f) => (f as AdminApiFailure).retryAt, (_) => null),
      DateTime.utc(2026, 11, 28, 10),
    );
  });
}
