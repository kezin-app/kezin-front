import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:equatable/equatable.dart';

/// Why a restore or a lifted decision was made (`LiftReason`; AD-17).
enum ActionLiftReason { appealUpheld, moderatorLifted }

/// One action to apply (`AdminReportActionCreateRequest`, BRQ-13 S2).
final class ActionRequest extends Equatable {
  const ActionRequest({
    required this.type,
    required this.targetType,
    required this.targetId,
    this.caseId,
    this.ruleCode,
    this.reason,
    this.severity,
    this.restrictionKind,
    this.durationDays,
    this.isInterim = false,
    this.revertsActionId,
    this.automatedDecisionId,
    this.evidenceRef,
    this.authorityOrderRef,
    this.expectedTargetState,
    this.liftReason,
    this.reviewRound,
    this.isSuspectedMinor = false,
  });

  /// Null only for removal on an authority order without a case (A8).
  final String? caseId;
  final CaseActionType type;
  final ReportTargetType targetType;
  final String targetId;

  /// "P1" to "P19" or "R1" to "R17".
  final String? ruleCode;
  final String? reason;
  final ReportSeverity? severity;

  /// Required for a restriction.
  final CaseRestrictionKind? restrictionKind;

  /// Restrict 7 to 30, suspend 7 to 90.
  final int? durationDays;

  /// An S1 interim measure (BRQ-13 S1 step 4).
  final bool isInterim;

  /// The earlier action a restore reverts.
  final String? revertsActionId;
  final String? automatedDecisionId;
  final String? evidenceRef;
  final String? authorityOrderRef;

  /// The event state the moderator saw; the server rejects the action when
  /// the event changed meanwhile.
  final String? expectedTargetState;

  /// Only for a restore or a lifted decision.
  final ActionLiftReason? liftReason;

  /// The review round of the `event_review` case; required for
  /// `approve_event` and `decline_event`.
  final int? reviewRound;

  /// A suspension of a suspected minor: starts the 7-day age check
  /// (BRQ-13 A7). Only for `suspend`.
  final bool isSuspectedMinor;

  /// The same action on the case [caseId].
  ActionRequest forCase(String caseId) => ActionRequest(
    caseId: caseId,
    type: type,
    targetType: targetType,
    targetId: targetId,
    ruleCode: ruleCode,
    reason: reason,
    severity: severity,
    restrictionKind: restrictionKind,
    durationDays: durationDays,
    isInterim: isInterim,
    revertsActionId: revertsActionId,
    automatedDecisionId: automatedDecisionId,
    evidenceRef: evidenceRef,
    authorityOrderRef: authorityOrderRef,
    expectedTargetState: expectedTargetState,
    liftReason: liftReason,
    reviewRound: reviewRound,
    isSuspectedMinor: isSuspectedMinor,
  );

  @override
  List<Object?> get props => [
    caseId,
    type,
    targetType,
    targetId,
    ruleCode,
    reason,
    severity,
    restrictionKind,
    durationDays,
    isInterim,
    revertsActionId,
    automatedDecisionId,
    evidenceRef,
    authorityOrderRef,
    expectedTargetState,
    liftReason,
    reviewRound,
    isSuspectedMinor,
  ];
}
