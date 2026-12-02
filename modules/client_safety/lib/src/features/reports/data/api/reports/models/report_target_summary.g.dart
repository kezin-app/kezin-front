// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_target_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportTargetSummary _$ReportTargetSummaryFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['target_type', 'target_id', 'title'],
    requiredKeys: const ['target_type', 'target_id', 'title'],
    disallowNullValues: const ['target_type', 'title'],
  );
  return ReportTargetSummary(
    targetType: ReportTargetSummary._read_targetType(json['target_type']),
    targetId: json['target_id'] as String?,
    title: json['title'] as String,
  );
}

Map<String, dynamic> _$ReportTargetSummaryToJson(
  ReportTargetSummary instance,
) => <String, dynamic>{
  'target_type': ?ReportTargetSummary._write_targetType(instance.targetType),
  'target_id': instance.targetId,
  'title': instance.title,
};
