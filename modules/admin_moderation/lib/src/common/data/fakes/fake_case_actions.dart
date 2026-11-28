import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// The moderation actions staff applied since the app started, shared by
/// the fake case data source (the case shows them) and the fake action data
/// source (it writes them). Keys are case ids. It stands in for the server's
/// storage until the reports backend exists, and keeps which action a
/// restore reverted, so the earlier action shows as reverted, seeded or not.
@lazySingleton
class FakeCaseActions {
  final Map<String, List<AdminReportActionResponse>> _byCase = {};
  final Map<String, String> _revertedBy = {};

  /// The actions written for [caseId], oldest first, with their status.
  List<AdminReportActionResponse> of(String caseId) => [
    for (final action in _byCase[caseId] ?? const <AdminReportActionResponse>[])
      withRevert(action),
  ];

  /// Keeps [action] as written for [caseId].
  void add(String caseId, AdminReportActionResponse action) =>
      (_byCase[caseId] ??= []).add(action);

  /// Marks [revertedId] as reverted by the restore [restoreId].
  void revert(String revertedId, String restoreId) =>
      _revertedBy[revertedId] = restoreId;

  /// [action] as the server shows it now: reverted once a restore says so.
  AdminReportActionResponse withRevert(AdminReportActionResponse action) {
    final restoreId = _revertedBy[action.moderationActionId];
    if (restoreId == null) return action;
    return AdminReportActionResponse(
      moderationActionId: action.moderationActionId,
      caseId: action.caseId,
      groupId: action.groupId,
      actorKind: action.actorKind,
      actor: action.actor,
      actionType: action.actionType,
      restrictionKind: action.restrictionKind,
      targetType: action.targetType,
      targetId: action.targetId,
      subject: action.subject,
      ruleCode: action.ruleCode,
      reason: action.reason,
      severity: action.severity,
      isInterim: action.isInterim,
      isSuspectedMinor: action.isSuspectedMinor,
      ageCheckDueAt: action.ageCheckDueAt,
      ageCheckOutcome: action.ageCheckOutcome,
      startsAt: action.startsAt,
      endsAt: action.endsAt,
      appealUntil: action.appealUntil,
      revertsActionId: action.revertsActionId,
      revertedByActionId: restoreId,
      automatedDecisionId: action.automatedDecisionId,
      evidenceRef: action.evidenceRef,
      authorityOrderRef: action.authorityOrderRef,
      expectedTargetState: action.expectedTargetState,
      reviewRound: action.reviewRound,
      restoreReason: action.restoreReason,
      rejectedAt: action.rejectedAt,
      rejectionReason: action.rejectionReason,
      status: AdminReportActionStatus.reverted,
      createdAt: action.createdAt,
    );
  }
}
