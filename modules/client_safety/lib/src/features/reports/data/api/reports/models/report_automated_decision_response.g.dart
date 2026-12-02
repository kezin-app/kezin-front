// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_automated_decision_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportAutomatedDecisionResponse _$ReportAutomatedDecisionResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'automated_decision_id',
      'decision_type',
      'title',
      'explanation',
      'metric',
      'how_to_lift',
      'subject',
      'applied_at',
      'ends_at',
      'status',
      'lifted_at',
      'lift_reason',
      'can_appeal',
      'appeal_case_id',
      'appeal_status',
      'appeal_outcome',
    ],
    requiredKeys: const [
      'automated_decision_id',
      'decision_type',
      'title',
      'explanation',
      'metric',
      'how_to_lift',
      'subject',
      'applied_at',
      'ends_at',
      'status',
      'lifted_at',
      'lift_reason',
      'can_appeal',
      'appeal_case_id',
      'appeal_status',
      'appeal_outcome',
    ],
    disallowNullValues: const [
      'automated_decision_id',
      'decision_type',
      'title',
      'explanation',
      'how_to_lift',
      'applied_at',
      'status',
      'can_appeal',
    ],
  );
  return ReportAutomatedDecisionResponse(
    automatedDecisionId: json['automated_decision_id'] as String,
    decisionType: ReportAutomatedDecisionResponse._read_decisionType(
      json['decision_type'],
    ),
    title: json['title'] as String,
    explanation: json['explanation'] as String,
    metric: json['metric'] == null
        ? null
        : ReportAutomatedDecisionMetric.fromJson(
            json['metric'] as Map<String, dynamic>,
          ),
    howToLift: json['how_to_lift'] as String,
    subject: json['subject'] == null
        ? null
        : ReportTargetSummary.fromJson(json['subject'] as Map<String, dynamic>),
    appliedAt: ReportAutomatedDecisionResponse._read_appliedAt(
      json['applied_at'],
    ),
    endsAt: ReportAutomatedDecisionResponse._read_endsAt(json['ends_at']),
    status: ReportAutomatedDecisionResponse._read_status(json['status']),
    liftedAt: ReportAutomatedDecisionResponse._read_liftedAt(json['lifted_at']),
    liftReason: ReportAutomatedDecisionResponse._read_liftReason(
      json['lift_reason'],
    ),
    canAppeal: json['can_appeal'] as bool,
    appealCaseId: json['appeal_case_id'] as String?,
    appealStatus: ReportAutomatedDecisionResponse._read_appealStatus(
      json['appeal_status'],
    ),
    appealOutcome: ReportAutomatedDecisionResponse._read_appealOutcome(
      json['appeal_outcome'],
    ),
  );
}

Map<String, dynamic> _$ReportAutomatedDecisionResponseToJson(
  ReportAutomatedDecisionResponse instance,
) => <String, dynamic>{
  'automated_decision_id': instance.automatedDecisionId,
  'decision_type': ?ReportAutomatedDecisionResponse._write_decisionType(
    instance.decisionType,
  ),
  'title': instance.title,
  'explanation': instance.explanation,
  'metric': instance.metric?.toJson(),
  'how_to_lift': instance.howToLift,
  'subject': instance.subject?.toJson(),
  'applied_at': ?ReportAutomatedDecisionResponse._write_appliedAt(
    instance.appliedAt,
  ),
  'ends_at': ReportAutomatedDecisionResponse._write_endsAt(instance.endsAt),
  'status': ?ReportAutomatedDecisionResponse._write_status(instance.status),
  'lifted_at': ReportAutomatedDecisionResponse._write_liftedAt(
    instance.liftedAt,
  ),
  'lift_reason': ReportAutomatedDecisionResponse._write_liftReason(
    instance.liftReason,
  ),
  'can_appeal': instance.canAppeal,
  'appeal_case_id': instance.appealCaseId,
  'appeal_status': ReportAutomatedDecisionResponse._write_appealStatus(
    instance.appealStatus,
  ),
  'appeal_outcome': ReportAutomatedDecisionResponse._write_appealOutcome(
    instance.appealOutcome,
  ),
};
