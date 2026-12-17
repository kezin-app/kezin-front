import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/action_repository.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/apply_action_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../helpers/case_fixtures.dart';

class _MockActions extends Mock implements ActionRepository {}

class _MockCases extends Mock implements CaseRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-1',
  email: 'm@example.test',
  displayName: 'M',
  role: role,
);

ActionRequest _hide({String? rule = 'R6', String? reason = 'Harassment'}) =>
    ActionRequest(
      caseId: 'case-1',
      type: CaseActionType.hideContent,
      targetType: ReportTargetType.event,
      targetId: 'target-1',
      ruleCode: rule,
      reason: reason,
    );

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : null,
  (_) => null,
);

void main() {
  late _MockActions actions;
  late _MockCases cases;
  late _MockSession session;
  late ApplyActionUseCase useCase;

  setUpAll(() {
    registerFallbackValue(_hide());
  });

  setUp(() {
    actions = _MockActions();
    cases = _MockCases();
    session = _MockSession();
    useCase = ApplyActionUseCase(actions, cases, session);
    when(
      () => session.currentStaff,
    ).thenReturn(_staff(AdminStaffRole.moderator));
    when(
      () => actions.createAction(any()),
    ).thenAnswer((_) async => Right(caseAction()));
    when(
      () => cases.getCase(any()),
    ).thenAnswer((_) async => Right(caseDetail()));
  });

  for (final role in [
    AdminStaffRole.moderator,
    AdminStaffRole.admin,
    AdminStaffRole.superAdmin,
  ]) {
    test('${role.name} applies the action and the case reloads', () async {
      when(() => session.currentStaff).thenReturn(_staff(role));

      final result = await useCase(ApplyActionParams(request: _hide()));

      final applied = result.getOrElse(() => throw StateError('failed'));
      expect(applied.action.id, 'action-1');
      expect(applied.detail?.caseId, 'case-1');
      expect(applied.followUpFailure, isNull);
      verify(() => actions.createAction(any())).called(1);
      verify(() => cases.getCase('case-1')).called(1);
    });
  }

  test('support is forbidden and nothing is requested', () async {
    when(
      () => session.currentStaff,
    ).thenReturn(_staff(AdminStaffRole.support));

    final result = await useCase(ApplyActionParams(request: _hide()));

    final failure = result.swap().getOrElse(() => throw StateError('ok'));
    expect(failure.isForbidden, isTrue);
    verifyNever(() => actions.createAction(any()));
  });

  test('nobody signed in is unauthorized and nothing is requested', () async {
    when(() => session.currentStaff).thenReturn(null);

    final result = await useCase(ApplyActionParams(request: _hide()));

    expect(result.isLeft(), isTrue);
    verifyNever(() => actions.createAction(any()));
  });

  test('a missing rule or reason is refused before any request', () async {
    for (final request in [_hide(rule: null), _hide(reason: '  ')]) {
      final result = await useCase(ApplyActionParams(request: request));
      expect(_code(result), 'ADMIN_REPORT_RULE_REQUIRED');
    }
    verifyNever(() => actions.createAction(any()));
  });

  test('an approval needs no rule, but its review round is sent', () async {
    final result = await useCase(
      const ApplyActionParams(
        request: ActionRequest(
          caseId: 'case-1',
          type: CaseActionType.approveEvent,
          targetType: ReportTargetType.event,
          targetId: 'event-1',
          expectedTargetState: 'under_review',
          reviewRound: 2,
        ),
      ),
    );

    expect(result.isRight(), isTrue);
    final sent =
        verify(() => actions.createAction(captureAny())).captured.single
            as ActionRequest;
    expect(sent.type, CaseActionType.approveEvent);
    expect(sent.ruleCode, isNull);
    expect(sent.reason, isNull);
    expect(sent.reviewRound, 2);
    expect(sent.expectedTargetState, 'under_review');
  });

  test('a decline needs a rule and a reason before any request', () async {
    final result = await useCase(
      const ApplyActionParams(
        request: ActionRequest(
          caseId: 'case-1',
          type: CaseActionType.declineEvent,
          targetType: ReportTargetType.event,
          targetId: 'event-1',
          reviewRound: 1,
        ),
      ),
    );

    expect(_code(result), 'ADMIN_REPORT_RULE_REQUIRED');
    verifyNever(() => actions.createAction(any()));
  });

  test('an event decision without a review round is refused', () async {
    final result = await useCase(
      const ApplyActionParams(
        request: ActionRequest(
          caseId: 'case-1',
          type: CaseActionType.approveEvent,
          targetType: ReportTargetType.event,
          targetId: 'event-1',
        ),
      ),
    );

    expect(_code(result), 'VALIDATION_ERROR');
    verifyNever(() => actions.createAction(any()));
  });

  test('the review round is not sent with another action', () async {
    await useCase(
      const ApplyActionParams(
        request: ActionRequest(
          caseId: 'case-1',
          type: CaseActionType.hideContent,
          targetType: ReportTargetType.event,
          targetId: 'event-1',
          ruleCode: 'R6',
          reason: 'Harassment',
          reviewRound: 3,
        ),
      ),
    );

    final sent =
        verify(() => actions.createAction(captureAny())).captured.single
            as ActionRequest;
    expect(sent.reviewRound, isNull);
  });

  test('a duration outside the range is refused before any request', () async {
    final result = await useCase(
      const ApplyActionParams(
        request: ActionRequest(
          caseId: 'case-1',
          type: CaseActionType.suspend,
          targetType: ReportTargetType.user,
          targetId: 'user-1',
          ruleCode: 'P12',
          reason: 'Threats',
          durationDays: 100,
        ),
      ),
    );

    expect(_code(result), 'ADMIN_REPORT_DURATION_INVALID');
    verifyNever(() => actions.createAction(any()));
  });

  test('a restore needs no rule and no reason and is sent as lifted', () async {
    await useCase(
      const ApplyActionParams(
        request: ActionRequest(
          caseId: 'case-1',
          type: CaseActionType.restore,
          targetType: ReportTargetType.event,
          targetId: 'target-1',
          revertsActionId: 'action-9',
          reason: '  ',
        ),
      ),
    );

    final sent =
        verify(() => actions.createAction(captureAny())).captured.single
            as ActionRequest;
    expect(sent.revertsActionId, 'action-9');
    expect(sent.ruleCode, isNull);
    expect(sent.reason, isNull);
    expect(sent.liftReason, ActionLiftReason.moderatorLifted);
  });

  test('fields a type does not use are dropped and texts trimmed', () async {
    await useCase(
      const ApplyActionParams(
        request: ActionRequest(
          caseId: 'case-1',
          type: CaseActionType.warn,
          targetType: ReportTargetType.user,
          targetId: 'user-1',
          ruleCode: 'P6',
          reason: '  Fraud  ',
          durationDays: 14,
          revertsActionId: 'action-9',
          evidenceRef: '   ',
          authorityOrderRef: ' ord-1 ',
        ),
      ),
    );

    final sent =
        verify(() => actions.createAction(captureAny())).captured.single
            as ActionRequest;
    expect(sent.durationDays, isNull);
    expect(sent.revertsActionId, isNull);
    expect(sent.reason, 'Fraud');
    expect(sent.evidenceRef, isNull);
    expect(sent.authorityOrderRef, 'ord-1');
  });

  test('a server failure comes back and the case is not reloaded', () async {
    when(() => actions.createAction(any())).thenAnswer(
      (_) async => const Left(
        AdminApiFailure(
          source: 'test',
          statusCode: 409,
          errorCode: 'ADMIN_REPORT_TARGET_STATE_CONFLICT',
          details: FailureDetails(statusCode: 409),
        ),
      ),
    );

    final result = await useCase(ApplyActionParams(request: _hide()));

    expect(_code(result), 'ADMIN_REPORT_TARGET_STATE_CONFLICT');
    verifyNever(() => cases.getCase(any()));
  });

  test(
    'a case that fails to reload still reports the applied action',
    () async {
      when(() => cases.getCase(any())).thenAnswer(
        (_) async => const Left(UnauthorizedFailure(source: 'test')),
      );

      final result = await useCase(ApplyActionParams(request: _hide()));

      final applied = result.getOrElse(() => throw StateError('failed'));
      expect(applied.detail, isNull);
    },
  );

  group('the P19 follow-up', () {
    ActionRequest suspend(int days) => ActionRequest(
      caseId: 'case-1',
      type: CaseActionType.suspend,
      targetType: ReportTargetType.user,
      targetId: 'user-1',
      ruleCode: 'P19',
      reason: 'Dating event',
      durationDays: days,
    );

    ActionRequest remove() => const ActionRequest(
      caseId: 'case-1',
      type: CaseActionType.removeContent,
      targetType: ReportTargetType.event,
      targetId: 'target-1',
      ruleCode: 'P19',
      reason: 'Dating event',
    );

    test('removes the content and suspends 7 to 30 days in one flow', () async {
      final result = await useCase(
        ApplyActionParams(request: remove(), followUp: suspend(14)),
      );

      expect(result.isRight(), isTrue);
      final sent = verify(() => actions.createAction(captureAny())).captured
          .cast<ActionRequest>();
      expect(sent.map((request) => request.type), [
        CaseActionType.removeContent,
        CaseActionType.suspend,
      ]);
      verify(() => cases.getCase('case-1')).called(1);
    });

    test('a suspension over 30 days is refused before any request', () async {
      final result = await useCase(
        ApplyActionParams(request: remove(), followUp: suspend(45)),
      );

      expect(_code(result), 'ADMIN_REPORT_DURATION_INVALID');
      verifyNever(() => actions.createAction(any()));
    });

    test(
      'a failing second call keeps the first and reports the failure',
      () async {
        var calls = 0;
        when(() => actions.createAction(any())).thenAnswer((_) async {
          calls++;
          return calls == 1
              ? Right(caseAction())
              : const Left(UnauthorizedFailure(source: 'test'));
        });

        final result = await useCase(
          ApplyActionParams(request: remove(), followUp: suspend(14)),
        );

        final applied = result.getOrElse(() => throw StateError('failed'));
        expect(applied.followUpFailure, isNotNull);
        expect(applied.detail, isNotNull);
      },
    );
  });
}
