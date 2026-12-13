import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/features/case/domain/analytics/case_events.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_rules.dart';
import 'package:admin_moderation/src/features/case/domain/entities/applied_action.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/action_repository.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class ApplyActionParams extends Equatable {
  const ApplyActionParams({required this.request, this.followUp});

  /// The action to apply.
  final ActionRequest request;

  /// A second action sent right after the first one succeeded: the
  /// suspension that follows the removal of a confirmed P19 event (BRQ-13
  /// AC5).
  final ActionRequest? followUp;

  @override
  List<Object?> get props => [request, followUp];
}

/// Applies a moderation action (BRQ-13 S2 steps 1-4): checks the role,
/// refuses an action without its rule, reason or duration before any
/// request, creates the action, then reloads the case so the screen shows
/// what the server has. Support is read-only: with that role (or nobody
/// signed in) it makes no request and fails as forbidden (BRQ-13 4.2). A
/// restore or a lifted decision is sent as lifted by a moderator. When a
/// [ApplyActionParams.followUp] fails the first action stays applied and
/// the failure comes back in the result. The notification of the subject is
/// the server's.
@lazySingleton
class ApplyActionUseCase extends UseCase<AppliedAction, ApplyActionParams> {
  ApplyActionUseCase(this._actions, this._cases, this._session);

  final ActionRepository _actions;
  final CaseRepository _cases;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<AppliedAction> call(ApplyActionParams params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) {
      return Left(UnauthorizedFailure(source: source));
    }
    if (staff.role == AdminStaffRole.support) {
      return Left(_failure(source, 403, 'FORBIDDEN'));
    }
    final request = _prepared(params.request);
    final followRequest = params.followUp;
    final followUp = followRequest == null ? null : _prepared(followRequest);
    final refused = _refusal(request, source);
    if (refused != null) return Left(refused);
    if (followUp != null) {
      final followRefused = _refusal(
        followUp,
        source,
        durationOverride: ActionRules.p19SuspendDuration,
      );
      if (followRefused != null) return Left(followRefused);
    }

    final first = await _actions.createAction(request);
    return first.fold(
      (failure) => Future.value(Left(failure)),
      (created) async => Right(await _afterFirst(created, request, followUp)),
    );
  }

  Future<AppliedAction> _afterFirst(
    CaseAction created,
    ActionRequest request,
    ActionRequest? followUp,
  ) async {
    Failure? followUpFailure;
    if (followUp != null) {
      final second = await _actions.createAction(followUp);
      followUpFailure = second.fold((failure) => failure, (_) => null);
    }
    final caseId = request.caseId;
    final reloaded = caseId == null ? null : await _cases.getCase(caseId);
    final detail = reloaded?.fold((_) => null, (detail) => detail);
    unawaited(
      Analytics.track(
        CaseUseCaseEvent.success(
          'apply_action',
          properties: {
            'type': request.type.name,
            'interim': request.isInterim,
            'follow_up': followUp != null,
            'suspected_minor': request.isSuspectedMinor,
          },
        ),
      ),
    );
    return AppliedAction(
      action: created,
      detail: detail,
      followUpFailure: followUpFailure,
    );
  }

  /// [request] with the fields its type does not use dropped, so the
  /// server never gets a duration for a warning.
  static ActionRequest _prepared(ActionRequest request) {
    final needsRule = ActionRules.needsRuleAndReason(request.type);
    final reason = request.reason?.trim();
    final evidence = request.evidenceRef?.trim();
    final order = request.authorityOrderRef?.trim();
    final lifts =
        request.type == CaseActionType.restore ||
        request.type == CaseActionType.liftAutomatedDecision;
    return ActionRequest(
      caseId: request.caseId,
      type: request.type,
      targetType: request.targetType,
      targetId: request.targetId,
      ruleCode: needsRule || request.ruleCode != null ? request.ruleCode : null,
      reason: reason == null || reason.isEmpty ? null : reason,
      severity: request.severity,
      restrictionKind: request.type == CaseActionType.restrict
          ? request.restrictionKind
          : null,
      durationDays:
          ActionRules.durationOf(
                request.type,
                suspectedMinor: request.isSuspectedMinor,
              ) ==
              null
          ? null
          : request.durationDays,
      isInterim: request.isInterim,
      revertsActionId: request.type == CaseActionType.restore
          ? request.revertsActionId
          : null,
      automatedDecisionId: request.type == CaseActionType.liftAutomatedDecision
          ? request.automatedDecisionId
          : null,
      evidenceRef: evidence == null || evidence.isEmpty ? null : evidence,
      authorityOrderRef: order == null || order.isEmpty ? null : order,
      expectedTargetState: request.expectedTargetState,
      liftReason: lifts
          ? (request.liftReason ?? ActionLiftReason.moderatorLifted)
          : null,
      reviewRound: ActionRules.isEventDecision(request.type)
          ? request.reviewRound
          : null,
      isSuspectedMinor:
          request.type == CaseActionType.suspend && request.isSuspectedMinor,
    );
  }

  /// Why [request] would be refused before any request, or null.
  AdminApiFailure? refusalOf(ActionRequest request, String source) =>
      _refusal(_prepared(request), source);

  AdminApiFailure? _refusal(
    ActionRequest request,
    String source, {
    ActionDurationRange? durationOverride,
  }) {
    final errors = ActionRules.validate(
      request,
      durationOverride: durationOverride,
    );
    if (errors.contains(ActionFieldError.ruleMissing) ||
        errors.contains(ActionFieldError.reasonMissing)) {
      return _failure(source, 422, 'ADMIN_REPORT_RULE_REQUIRED');
    }
    if (errors.contains(ActionFieldError.durationInvalid)) {
      return _failure(source, 422, 'ADMIN_REPORT_DURATION_INVALID');
    }
    if (errors.contains(ActionFieldError.reviewRoundMissing)) {
      return _failure(source, 422, 'VALIDATION_ERROR');
    }
    if (errors.contains(ActionFieldError.restrictionKindMissing)) {
      return _failure(source, 422, 'VALIDATION_ERROR');
    }
    return null;
  }

  AdminApiFailure _failure(String source, int status, String code) =>
      AdminApiFailure(
        source: source,
        statusCode: status,
        errorCode: code,
        details: FailureDetails(statusCode: status),
      );
}
