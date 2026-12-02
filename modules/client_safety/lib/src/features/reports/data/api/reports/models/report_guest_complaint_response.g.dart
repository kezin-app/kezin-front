// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_guest_complaint_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportGuestComplaintResponse _$ReportGuestComplaintResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['case_number', 'created_at', 'due_at'],
    requiredKeys: const ['case_number', 'created_at', 'due_at'],
    disallowNullValues: const ['case_number', 'created_at', 'due_at'],
  );
  return ReportGuestComplaintResponse(
    caseNumber: json['case_number'] as String,
    createdAt: ReportGuestComplaintResponse._read_createdAt(json['created_at']),
    dueAt: ReportGuestComplaintResponse._read_dueAt(json['due_at']),
  );
}

Map<String, dynamic> _$ReportGuestComplaintResponseToJson(
  ReportGuestComplaintResponse instance,
) => <String, dynamic>{
  'case_number': instance.caseNumber,
  'created_at': ?ReportGuestComplaintResponse._write_createdAt(
    instance.createdAt,
  ),
  'due_at': ?ReportGuestComplaintResponse._write_dueAt(instance.dueAt),
};
