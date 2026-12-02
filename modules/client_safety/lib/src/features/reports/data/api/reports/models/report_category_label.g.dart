// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_category_label.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportCategoryLabel _$ReportCategoryLabelFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['code', 'label'],
    requiredKeys: const ['code', 'label'],
    disallowNullValues: const ['code', 'label'],
  );
  return ReportCategoryLabel(
    code: ReportCategoryLabel._read_code(json['code']),
    label: json['label'] as String,
  );
}

Map<String, dynamic> _$ReportCategoryLabelToJson(
  ReportCategoryLabel instance,
) => <String, dynamic>{
  'code': ?ReportCategoryLabel._write_code(instance.code),
  'label': instance.label,
};
