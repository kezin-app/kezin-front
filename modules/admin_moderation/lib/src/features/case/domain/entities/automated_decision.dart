import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:equatable/equatable.dart';

/// What an automated decision did
/// (`AdminReportAutomatedDecision.decision_type`).
enum AutomatedDecisionType {
  approvalOnlyJoining,
  invitationCooldown,
  eventAutoHide,
}

/// How the metric of an automated decision is counted.
enum AutomatedDecisionUnit { percent, count }

/// One automated decision of a user (`AdminReportAutomatedDecision`,
/// BRQ-11 S4, R7): the metric that crossed its threshold, when it applied
/// and ended, and whether it was lifted.
final class AutomatedDecision extends Equatable {
  const AutomatedDecision({
    required this.id,
    required this.userId,
    required this.type,
    required this.metricName,
    required this.metricValue,
    required this.threshold,
    required this.unit,
    required this.isLifted,
    required this.appliedAt,
    this.subjectId,
    this.endsAt,
    this.liftedAt,
    this.liftReason,
  });

  final String id;
  final String userId;
  final AutomatedDecisionType type;

  /// The event an auto-hide hid.
  final String? subjectId;
  final String metricName;
  final int metricValue;
  final int threshold;
  final AutomatedDecisionUnit unit;
  final bool isLifted;
  final DateTime appliedAt;
  final DateTime? endsAt;
  final DateTime? liftedAt;
  final ActionLiftReason? liftReason;

  @override
  List<Object?> get props => [
    id,
    userId,
    type,
    subjectId,
    metricName,
    metricValue,
    threshold,
    unit,
    isLifted,
    appliedAt,
    endsAt,
    liftedAt,
    liftReason,
  ];
}
