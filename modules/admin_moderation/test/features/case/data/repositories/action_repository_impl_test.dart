import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/data/datasources/action_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/repositories/action_repository_impl.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/case_fixtures.dart';

class _MockSource extends Mock implements ActionRemoteDataSource {}

AdminReportActionResponse _response() => AdminReportActionResponse(
  moderationActionId: 'action-1',
  caseId: 'case-1',
  groupId: null,
  actorKind: AdminReportActionResponseActorKind.staff,
  actor: const AdminReportStaffRef(
    userId: 'staff-1',
    displayName: 'Moderator',
    role: StaffRole.moderator,
  ),
  actionType: AdminReportActionType.suspend,
  restrictionKind: AdminReportRestrictionKind.invitationCooldown,
  targetType: AdminReportActionTargetType.user,
  targetId: 'user-1',
  subject: null,
  ruleCode: const AdminReportRuleCode('P12'),
  reason: 'Threats',
  severity: AdminReportSeverity.s2,
  isInterim: true,
  isSuspectedMinor: false,
  ageCheckDueAt: null,
  ageCheckOutcome: null,
  startsAt: DateTime.utc(2026, 11, 27, 10),
  endsAt: DateTime.utc(2026, 12, 11, 10),
  appealUntil: null,
  revertsActionId: 'action-0',
  revertedByActionId: null,
  automatedDecisionId: null,
  evidenceRef: 'doc-7',
  authorityOrderRef: 'ord-3',
  expectedTargetState: null,
  reviewRound: null,
  restoreReason: null,
  rejectedAt: DateTime.utc(2026, 11, 27, 12),
  rejectionReason: null,
  status: AdminReportActionStatus.scheduled,
  createdAt: DateTime.utc(2026, 11, 27, 10),
);

void main() {
  late _MockSource source;
  late ActionRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      const AdminReportActionCreateRequest(
        caseId: null,
        actionType: AdminReportActionType.warn,
        targetType: AdminReportActionTargetType.user,
        targetId: 'x',
        ruleCode: null,
        reason: null,
        severity: null,
        restrictionKind: null,
        durationDays: null,
        isInterim: false,
        isSuspectedMinor: false,
        revertsActionId: null,
        automatedDecisionId: null,
        evidenceRef: null,
        authorityOrderRef: null,
        expectedTargetState: null,
        reviewRound: null,
      ),
    );
  });

  setUp(() {
    source = _MockSource();
    repository = ActionRepositoryImpl(source);
  });

  test('sends the request in the contract shape', () async {
    when(() => source.createAction(any())).thenAnswer((_) async => _response());

    await repository.createAction(
      const ActionRequest(
        caseId: 'case-1',
        type: CaseActionType.restrict,
        targetType: ReportTargetType.user,
        targetId: 'user-1',
        ruleCode: 'P15',
        reason: 'Spam',
        severity: ReportSeverity.s3,
        restrictionKind: CaseRestrictionKind.approvalOnlyJoining,
        durationDays: 14,
        isInterim: true,
        evidenceRef: 'doc-7',
        expectedTargetState: 'published',
        liftReason: ActionLiftReason.appealUpheld,
      ),
    );

    final sent =
        verify(() => source.createAction(captureAny())).captured.single
            as AdminReportActionCreateRequest;
    expect(sent.caseId, 'case-1');
    expect(sent.actionType, AdminReportActionType.restrict);
    expect(sent.targetType, AdminReportActionTargetType.user);
    expect(sent.targetId, 'user-1');
    expect(sent.ruleCode?.value, 'P15');
    expect(sent.reason, 'Spam');
    expect(sent.severity, AdminReportSeverity.s3);
    expect(
      sent.restrictionKind,
      AdminReportRestrictionKind.approvalOnlyJoining,
    );
    expect(sent.durationDays, 14);
    expect(sent.isInterim, isTrue);
    expect(sent.isSuspectedMinor, isFalse);
    expect(sent.evidenceRef, 'doc-7');
    expect(sent.expectedTargetState, EventState.published);
    expect(sent.restoreReason, LiftReason.appealUpheld);
    expect(sent.toJson()['action_type'], 'restrict');
  });

  test('an event state it does not know is left out', () async {
    when(() => source.createAction(any())).thenAnswer((_) async => _response());

    await repository.createAction(
      const ActionRequest(
        caseId: 'case-1',
        type: CaseActionType.hideContent,
        targetType: ReportTargetType.event,
        targetId: 'event-1',
        expectedTargetState: 'mystery',
      ),
    );

    final sent =
        verify(() => source.createAction(captureAny())).captured.single
            as AdminReportActionCreateRequest;
    expect(sent.expectedTargetState, isNull);
  });

  test('maps the written action with its dates, evidence and revert', () async {
    when(() => source.createAction(any())).thenAnswer((_) async => _response());

    final result = await repository.createAction(
      const ActionRequest(
        caseId: 'case-1',
        type: CaseActionType.suspend,
        targetType: ReportTargetType.user,
        targetId: 'user-1',
      ),
    );

    final action = result.getOrElse(() => throw StateError('failed'));
    expect(action.type, CaseActionType.suspend);
    expect(action.status, CaseActionStatus.scheduled);
    expect(action.isInterim, isTrue);
    expect(action.ruleCode, 'P12');
    expect(action.targetType, ReportTargetType.user);
    expect(action.targetId, 'user-1');
    expect(action.restrictionKind, CaseRestrictionKind.invitationCooldown);
    expect(action.startsAt, DateTime.utc(2026, 11, 27, 10));
    expect(action.endsAt, DateTime.utc(2026, 12, 11, 10));
    expect(action.revertsActionId, 'action-0');
    expect(action.evidenceRef, 'doc-7');
    expect(action.authorityOrderRef, 'ord-3');
    expect(action.rejectedAt, DateTime.utc(2026, 11, 27, 12));
    expect(action.actor?.displayName, 'Moderator');
    expect(action.isRevertible, isFalse);
  });

  test('a server error keeps its error code', () async {
    when(() => source.createAction(any())).thenThrow(
      fakeAdminApiError(
        path: '/v1/admin/reports/actions',
        method: 'POST',
        statusCode: 422,
        errorCode: 'ADMIN_REPORT_RULE_REQUIRED',
      ),
    );

    final result = await repository.createAction(
      const ActionRequest(
        caseId: 'case-1',
        type: CaseActionType.warn,
        targetType: ReportTargetType.user,
        targetId: 'user-1',
      ),
    );

    final failure = result.swap().getOrElse(() => throw StateError('ok'));
    expect(failure, isA<AdminApiFailure>());
    expect(
      (failure as AdminApiFailure).errorCode,
      'ADMIN_REPORT_RULE_REQUIRED',
    );
  });

  test('isRevertible is for a measure in effect or scheduled', () {
    expect(caseAction().isRevertible, isTrue);
    expect(
      caseAction(status: CaseActionStatus.scheduled).isRevertible,
      isTrue,
    );
    expect(
      caseAction(status: CaseActionStatus.reverted).isRevertible,
      isFalse,
    );
    expect(caseAction(status: CaseActionStatus.ended).isRevertible, isFalse);
    expect(caseAction(type: CaseActionType.warn).isRevertible, isFalse);
    expect(caseAction(type: CaseActionType.restore).isRevertible, isFalse);
    expect(
      caseAction(rejectedAt: DateTime.utc(2026)).isRevertible,
      isFalse,
    );
  });
}
