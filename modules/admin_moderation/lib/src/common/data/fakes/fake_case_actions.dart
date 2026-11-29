import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// The moderation actions staff applied since the app started, shared by
/// the fake case data source (the case shows them) and the fake action data
/// source (it writes them). Keys are case ids. It stands in for the server's
/// storage until the reports backend exists, and keeps which action a
/// restore reverted, so the earlier action shows as reverted, seeded or not.
@lazySingleton
class FakeCaseActions {
  /// The age check of a suspected minor ends without a decision after 7
  /// days (BRQ-13 A7).
  static const ageCheckWindow = Duration(days: 7);

  /// The id prefix of the seeded suspensions of a suspected minor; the case
  /// id follows.
  static const suspectedMinorActionPrefix = 'fake-age-check-';

  final Map<String, List<AdminReportActionResponse>> _byCase = {};
  final Map<String, String> _revertedBy = {};
  final Map<String, AdminReportActionResponseAgeCheckOutcome> _ageOutcomes = {};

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

  /// Records how the age check of the suspension [actionId] ended.
  void resolveAgeCheck(
    String actionId,
    AdminReportActionResponseAgeCheckOutcome outcome,
  ) => _ageOutcomes[actionId] = outcome;

  /// The case an action written here belongs to, or null for one this store
  /// does not hold (a seeded action).
  String? caseIdOf(String actionId) {
    for (final entry in _byCase.entries) {
      if (entry.value.any((action) => action.moderationActionId == actionId)) {
        return entry.key;
      }
    }
    return null;
  }

  /// [action] as the server shows it now: reverted once a restore says so,
  /// with the outcome of its age check once it is decided.
  AdminReportActionResponse withRevert(AdminReportActionResponse action) {
    final restoreId = _revertedBy[action.moderationActionId];
    final outcome =
        _ageOutcomes[action.moderationActionId] ?? action.ageCheckOutcome;
    if (restoreId == null && outcome == action.ageCheckOutcome) return action;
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
      ageCheckOutcome: outcome,
      startsAt: action.startsAt,
      endsAt: action.endsAt,
      appealUntil: action.appealUntil,
      revertsActionId: action.revertsActionId,
      revertedByActionId: restoreId ?? action.revertedByActionId,
      automatedDecisionId: action.automatedDecisionId,
      evidenceRef: action.evidenceRef,
      authorityOrderRef: action.authorityOrderRef,
      expectedTargetState: action.expectedTargetState,
      reviewRound: action.reviewRound,
      restoreReason: action.restoreReason,
      rejectedAt: action.rejectedAt,
      rejectionReason: action.rejectionReason,
      status: restoreId == null
          ? action.status
          : AdminReportActionStatus.reverted,
      createdAt: action.createdAt,
    );
  }
}
