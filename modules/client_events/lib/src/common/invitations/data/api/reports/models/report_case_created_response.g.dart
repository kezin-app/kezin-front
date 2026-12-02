// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_case_created_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportCaseCreatedResponse _$ReportCaseCreatedResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'case_id',
      'case_number',
      'kind',
      'status',
      'created_at',
      'due_at',
      'review_due_at',
      'is_existing',
    ],
    disallowNullValues: const [
      'case_id',
      'case_number',
      'created_at',
      'due_at',
      'is_existing',
    ],
  );
  return ReportCaseCreatedResponse(
    caseId: json['case_id'] as String,
    caseNumber: json['case_number'] as String,
    kind: ReportCaseCreatedResponse._read_kind(json['kind']),
    status: ReportCaseCreatedResponse._read_status(json['status']),
    createdAt: ReportCaseCreatedResponse._read_createdAt(json['created_at']),
    dueAt: ReportCaseCreatedResponse._read_dueAt(json['due_at']),
    reviewDueAt: ReportCaseCreatedResponse._read_reviewDueAt(
      json['review_due_at'],
    ),
    isExisting: json['is_existing'] as bool,
    additionalProperties:
        ReportCaseCreatedResponse._extras(json, 'additional_properties') == null
        ? const {}
        : ReportCaseCreatedResponse._readExtras(
            ReportCaseCreatedResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$ReportCaseCreatedResponseToJson(
  ReportCaseCreatedResponse instance,
) => <String, dynamic>{
  'case_id': instance.caseId,
  'case_number': instance.caseNumber,
  'kind': ReportCaseCreatedResponse._write_kind(instance.kind),
  'status': ReportCaseCreatedResponse._write_status(instance.status),
  'created_at': ?ReportCaseCreatedResponse._write_createdAt(instance.createdAt),
  'due_at': ?ReportCaseCreatedResponse._write_dueAt(instance.dueAt),
  'review_due_at': ReportCaseCreatedResponse._write_reviewDueAt(
    instance.reviewDueAt,
  ),
  'is_existing': instance.isExisting,
};
