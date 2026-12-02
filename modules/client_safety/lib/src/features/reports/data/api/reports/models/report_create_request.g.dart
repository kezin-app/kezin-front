// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportCreateRequest _$ReportCreateRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'target_type',
      'target_id',
      'category',
      'description',
      'evidence_media_ids',
      'happened_offline',
      'offline_date',
      'contact_allowed',
      'is_depicted_person',
    ],
    requiredKeys: const [
      'target_type',
      'target_id',
      'category',
      'description',
      'evidence_media_ids',
      'happened_offline',
      'offline_date',
      'contact_allowed',
      'is_depicted_person',
    ],
    disallowNullValues: const [
      'target_type',
      'category',
      'description',
      'evidence_media_ids',
      'happened_offline',
      'contact_allowed',
      'is_depicted_person',
    ],
  );
  return ReportCreateRequest(
    targetType: ReportCreateRequest._read_targetType(json['target_type']),
    targetId: json['target_id'] as String?,
    category: ReportCreateRequest._read_category(json['category']),
    description: json['description'] as String,
    evidenceMediaIds: (json['evidence_media_ids'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    happenedOffline: json['happened_offline'] as bool,
    offlineDate: json['offline_date'] as String?,
    contactAllowed: json['contact_allowed'] as bool,
    isDepictedPerson: json['is_depicted_person'] as bool,
  );
}

Map<String, dynamic> _$ReportCreateRequestToJson(
  ReportCreateRequest instance,
) => <String, dynamic>{
  'target_type': ?ReportCreateRequest._write_targetType(instance.targetType),
  'target_id': instance.targetId,
  'category': ?ReportCreateRequest._write_category(instance.category),
  'description': instance.description,
  'evidence_media_ids': instance.evidenceMediaIds,
  'happened_offline': instance.happenedOffline,
  'offline_date': instance.offlineDate,
  'contact_allowed': instance.contactAllowed,
  'is_depicted_person': instance.isDepictedPerson,
};
