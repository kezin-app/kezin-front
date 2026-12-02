// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_appeal_subject.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportAppealSubject _$ReportAppealSubjectFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['subject_type', 'subject_id', 'title'],
    requiredKeys: const ['subject_type', 'subject_id', 'title'],
    disallowNullValues: const ['subject_type', 'subject_id', 'title'],
  );
  return ReportAppealSubject(
    subjectType: ReportAppealSubject._read_subjectType(json['subject_type']),
    subjectId: json['subject_id'] as String,
    title: json['title'] as String,
  );
}

Map<String, dynamic> _$ReportAppealSubjectToJson(
  ReportAppealSubject instance,
) => <String, dynamic>{
  'subject_type': ?ReportAppealSubject._write_subjectType(instance.subjectType),
  'subject_id': instance.subjectId,
  'title': instance.title,
};
