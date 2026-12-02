// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_rule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportRule _$ReportRuleFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['code', 'title'],
    requiredKeys: const ['code', 'title'],
    disallowNullValues: const ['code', 'title'],
  );
  return ReportRule(
    code: json['code'] as String,
    title: json['title'] as String,
  );
}

Map<String, dynamic> _$ReportRuleToJson(ReportRule instance) =>
    <String, dynamic>{'code': instance.code, 'title': instance.title};
