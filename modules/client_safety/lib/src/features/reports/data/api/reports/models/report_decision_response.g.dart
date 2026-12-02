// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_decision_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportDecisionResponse _$ReportDecisionResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'moderation_action_id',
      'decision_type',
      'title',
      'restriction_kind',
      'target',
      'rule',
      'facts',
      'decided_at',
      'starts_at',
      'ends_at',
      'status',
      'appeal_until',
      'can_appeal',
      'appeal_case_id',
    ],
    requiredKeys: const [
      'moderation_action_id',
      'decision_type',
      'title',
      'restriction_kind',
      'target',
      'rule',
      'facts',
      'decided_at',
      'starts_at',
      'ends_at',
      'status',
      'appeal_until',
      'can_appeal',
      'appeal_case_id',
    ],
    disallowNullValues: const [
      'moderation_action_id',
      'decision_type',
      'title',
      'target',
      'rule',
      'facts',
      'decided_at',
      'starts_at',
      'status',
      'can_appeal',
    ],
  );
  return ReportDecisionResponse(
    moderationActionId: json['moderation_action_id'] as String,
    decisionType: ReportDecisionResponse._read_decisionType(
      json['decision_type'],
    ),
    title: json['title'] as String,
    restrictionKind: ReportDecisionResponse._read_restrictionKind(
      json['restriction_kind'],
    ),
    target: ReportTargetSummary.fromJson(
      json['target'] as Map<String, dynamic>,
    ),
    rule: ReportRule.fromJson(json['rule'] as Map<String, dynamic>),
    facts: json['facts'] as String,
    decidedAt: ReportDecisionResponse._read_decidedAt(json['decided_at']),
    startsAt: ReportDecisionResponse._read_startsAt(json['starts_at']),
    endsAt: ReportDecisionResponse._read_endsAt(json['ends_at']),
    status: ReportDecisionResponse._read_status(json['status']),
    appealUntil: ReportDecisionResponse._read_appealUntil(json['appeal_until']),
    canAppeal: json['can_appeal'] as bool,
    appealCaseId: json['appeal_case_id'] as String?,
  );
}

Map<String, dynamic> _$ReportDecisionResponseToJson(
  ReportDecisionResponse instance,
) => <String, dynamic>{
  'moderation_action_id': instance.moderationActionId,
  'decision_type': ?ReportDecisionResponse._write_decisionType(
    instance.decisionType,
  ),
  'title': instance.title,
  'restriction_kind': ReportDecisionResponse._write_restrictionKind(
    instance.restrictionKind,
  ),
  'target': instance.target.toJson(),
  'rule': instance.rule.toJson(),
  'facts': instance.facts,
  'decided_at': ?ReportDecisionResponse._write_decidedAt(instance.decidedAt),
  'starts_at': ?ReportDecisionResponse._write_startsAt(instance.startsAt),
  'ends_at': ReportDecisionResponse._write_endsAt(instance.endsAt),
  'status': ?ReportDecisionResponse._write_status(instance.status),
  'appeal_until': ReportDecisionResponse._write_appealUntil(
    instance.appealUntil,
  ),
  'can_appeal': instance.canAppeal,
  'appeal_case_id': instance.appealCaseId,
};
