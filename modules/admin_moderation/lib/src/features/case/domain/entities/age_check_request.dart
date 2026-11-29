import 'package:admin_moderation/src/features/case/domain/entities/age_check_resolution.dart';
import 'package:equatable/equatable.dart';

/// The decision on the age check of one suspension
/// (`AdminReportAgeCheckRequest`, BRQ-13 A7; BRQ-01 A15).
final class AgeCheckRequest extends Equatable {
  const AgeCheckRequest({
    required this.caseId,
    required this.actionId,
    required this.resolution,
    required this.ruleCode,
    required this.reason,
    this.evidenceRef,
  });

  /// The case the suspension belongs to; reloaded after the decision.
  final String caseId;

  /// The suspension (`moderation_action_id`) whose check is decided.
  final String actionId;
  final AgeCheckResolution resolution;

  /// "P1" to "P19" or "R1" to "R17"; required.
  final String? ruleCode;

  /// Required.
  final String? reason;
  final String? evidenceRef;

  @override
  List<Object?> get props => [
    caseId,
    actionId,
    resolution,
    ruleCode,
    reason,
    evidenceRef,
  ];
}
