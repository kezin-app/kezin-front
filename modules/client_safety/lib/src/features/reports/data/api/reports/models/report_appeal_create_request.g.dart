// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_appeal_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportAppealCreateRequest _$ReportAppealCreateRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'subject_type',
      'subject_id',
      'description',
      'evidence_media_ids',
    ],
    requiredKeys: const [
      'subject_type',
      'subject_id',
      'description',
      'evidence_media_ids',
    ],
    disallowNullValues: const [
      'subject_type',
      'subject_id',
      'evidence_media_ids',
    ],
  );
  return ReportAppealCreateRequest(
    subjectType: ReportAppealCreateRequest._read_subjectType(
      json['subject_type'],
    ),
    subjectId: json['subject_id'] as String,
    description: json['description'] as String?,
    evidenceMediaIds: (json['evidence_media_ids'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
  );
}

Map<String, dynamic> _$ReportAppealCreateRequestToJson(
  ReportAppealCreateRequest instance,
) => <String, dynamic>{
  'subject_type': ?ReportAppealCreateRequest._write_subjectType(
    instance.subjectType,
  ),
  'subject_id': instance.subjectId,
  'description': instance.description,
  'evidence_media_ids': instance.evidenceMediaIds,
};
