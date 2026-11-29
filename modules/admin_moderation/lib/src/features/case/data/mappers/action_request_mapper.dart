import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/data/mappers/case_mapper.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';

extension ActionRequestMapper on ActionRequest {
  /// The request body. The event state is the contract's `EventState`; a
  /// state the client does not know is left out and the server decides.
  api.AdminReportActionCreateRequest toApi() {
    final rule = ruleCode;
    return api.AdminReportActionCreateRequest(
      caseId: caseId,
      actionType: type.toApi(),
      targetType: targetType.toActionTargetApi(),
      targetId: targetId,
      ruleCode: rule == null ? null : api.AdminReportRuleCode(rule),
      reason: reason,
      severity: severity?.toApi(),
      restrictionKind: restrictionKind?.toApi(),
      durationDays: durationDays,
      isInterim: isInterim,
      isSuspectedMinor: isSuspectedMinor,
      revertsActionId: revertsActionId,
      automatedDecisionId: automatedDecisionId,
      evidenceRef: evidenceRef,
      authorityOrderRef: authorityOrderRef,
      expectedTargetState: _eventState(expectedTargetState),
      reviewRound: reviewRound,
      restoreReason: switch (liftReason) {
        ActionLiftReason.appealUpheld => api.LiftReason.appealUpheld,
        ActionLiftReason.moderatorLifted => api.LiftReason.moderatorLifted,
        null => null,
      },
    );
  }

  static api.EventState? _eventState(String? value) {
    if (value == null) return null;
    for (final state in api.EventState.values) {
      if (state.value == value) return state;
    }
    return null;
  }
}

extension CaseActionTypeApiMapper on CaseActionType {
  api.AdminReportActionType toApi() => switch (this) {
    CaseActionType.approveEvent => api.AdminReportActionType.approveEvent,
    CaseActionType.declineEvent => api.AdminReportActionType.declineEvent,
    CaseActionType.hideContent => api.AdminReportActionType.hideContent,
    CaseActionType.removeContent => api.AdminReportActionType.removeContent,
    CaseActionType.hideProfilePhoto =>
      api.AdminReportActionType.hideProfilePhoto,
    CaseActionType.unpublishEvent => api.AdminReportActionType.unpublishEvent,
    CaseActionType.cancelEvent => api.AdminReportActionType.cancelEvent,
    CaseActionType.warn => api.AdminReportActionType.warn,
    CaseActionType.restrict => api.AdminReportActionType.restrict,
    CaseActionType.suspend => api.AdminReportActionType.suspend,
    CaseActionType.ban => api.AdminReportActionType.ban,
    CaseActionType.restore => api.AdminReportActionType.restore,
    CaseActionType.liftAutomatedDecision =>
      api.AdminReportActionType.liftAutomatedDecision,
  };
}

extension CaseRestrictionKindApiMapper on CaseRestrictionKind {
  api.AdminReportRestrictionKind toApi() => switch (this) {
    CaseRestrictionKind.noPublicEventCreation =>
      api.AdminReportRestrictionKind.noPublicEventCreation,
    CaseRestrictionKind.approvalOnlyJoining =>
      api.AdminReportRestrictionKind.approvalOnlyJoining,
    CaseRestrictionKind.invitationCooldown =>
      api.AdminReportRestrictionKind.invitationCooldown,
  };
}

extension ReportTargetTypeActionApiMapper on ReportTargetType {
  /// The target an action can have; a platform case has none, so the
  /// dialog never offers one (the user is the safe fallback).
  api.AdminReportActionTargetType toActionTargetApi() => switch (this) {
    ReportTargetType.event => api.AdminReportActionTargetType.event,
    ReportTargetType.user => api.AdminReportActionTargetType.user,
    ReportTargetType.avatar => api.AdminReportActionTargetType.avatar,
    ReportTargetType.coverPhoto => api.AdminReportActionTargetType.coverPhoto,
    ReportTargetType.message => api.AdminReportActionTargetType.message,
    ReportTargetType.photo => api.AdminReportActionTargetType.photo,
    ReportTargetType.invitation => api.AdminReportActionTargetType.invitation,
    ReportTargetType.platform => api.AdminReportActionTargetType.user,
  };
}
