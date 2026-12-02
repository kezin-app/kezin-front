// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_case_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportCaseResponse _$ReportCaseResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'case_id',
      'case_number',
      'kind',
      'target',
      'category',
      'description',
      'evidence',
      'happened_offline',
      'offline_date',
      'contact_allowed',
      'status',
      'created_at',
      'due_at',
      'review_due_at',
      'timeline',
      'reply',
      'appeal_until',
      'can_appeal',
      'appeal_case_id',
      'appeal_of',
    ],
    requiredKeys: const [
      'case_id',
      'case_number',
      'kind',
      'target',
      'category',
      'description',
      'evidence',
      'happened_offline',
      'offline_date',
      'contact_allowed',
      'status',
      'created_at',
      'due_at',
      'review_due_at',
      'timeline',
      'reply',
      'appeal_until',
      'can_appeal',
      'appeal_case_id',
      'appeal_of',
    ],
    disallowNullValues: const [
      'case_id',
      'case_number',
      'kind',
      'target',
      'category',
      'evidence',
      'happened_offline',
      'contact_allowed',
      'status',
      'created_at',
      'due_at',
      'timeline',
      'can_appeal',
    ],
  );
  return ReportCaseResponse(
    caseId: json['case_id'] as String,
    caseNumber: json['case_number'] as String,
    kind: ReportCaseResponse._read_kind(json['kind']),
    target: ReportTargetSummary.fromJson(
      json['target'] as Map<String, dynamic>,
    ),
    category: ReportCategoryLabel.fromJson(
      json['category'] as Map<String, dynamic>,
    ),
    description: json['description'] as String?,
    evidence: (json['evidence'] as List<dynamic>)
        .map((e) => MediaImage.fromJson(e as Map<String, dynamic>))
        .toList(),
    happenedOffline: json['happened_offline'] as bool,
    offlineDate: json['offline_date'] as String?,
    contactAllowed: json['contact_allowed'] as bool,
    status: ReportCaseResponse._read_status(json['status']),
    createdAt: ReportCaseResponse._read_createdAt(json['created_at']),
    dueAt: ReportCaseResponse._read_dueAt(json['due_at']),
    reviewDueAt: ReportCaseResponse._read_reviewDueAt(json['review_due_at']),
    timeline: (json['timeline'] as List<dynamic>)
        .map((e) => ReportCaseTimelineEntry.fromJson(e as Map<String, dynamic>))
        .toList(),
    reply: json['reply'] == null
        ? null
        : ReportCaseReply.fromJson(json['reply'] as Map<String, dynamic>),
    appealUntil: ReportCaseResponse._read_appealUntil(json['appeal_until']),
    canAppeal: json['can_appeal'] as bool,
    appealCaseId: json['appeal_case_id'] as String?,
    appealOf: json['appeal_of'] == null
        ? null
        : ReportAppealSubject.fromJson(
            json['appeal_of'] as Map<String, dynamic>,
          ),
  );
}

Map<String, dynamic> _$ReportCaseResponseToJson(
  ReportCaseResponse instance,
) => <String, dynamic>{
  'case_id': instance.caseId,
  'case_number': instance.caseNumber,
  'kind': ?ReportCaseResponse._write_kind(instance.kind),
  'target': instance.target.toJson(),
  'category': instance.category.toJson(),
  'description': instance.description,
  'evidence': instance.evidence.map((e) => e.toJson()).toList(),
  'happened_offline': instance.happenedOffline,
  'offline_date': instance.offlineDate,
  'contact_allowed': instance.contactAllowed,
  'status': ?ReportCaseResponse._write_status(instance.status),
  'created_at': ?ReportCaseResponse._write_createdAt(instance.createdAt),
  'due_at': ?ReportCaseResponse._write_dueAt(instance.dueAt),
  'review_due_at': ReportCaseResponse._write_reviewDueAt(instance.reviewDueAt),
  'timeline': instance.timeline.map((e) => e.toJson()).toList(),
  'reply': instance.reply?.toJson(),
  'appeal_until': ReportCaseResponse._write_appealUntil(instance.appealUntil),
  'can_appeal': instance.canAppeal,
  'appeal_case_id': instance.appealCaseId,
  'appeal_of': instance.appealOf?.toJson(),
};
