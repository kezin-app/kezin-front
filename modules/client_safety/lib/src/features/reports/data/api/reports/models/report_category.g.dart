// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_category.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportCategory _$ReportCategoryFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'code',
      'label',
      'shows_emergency_hint',
      'allows_image_rights_claim',
    ],
    requiredKeys: const [
      'code',
      'label',
      'shows_emergency_hint',
      'allows_image_rights_claim',
    ],
    disallowNullValues: const [
      'code',
      'label',
      'shows_emergency_hint',
      'allows_image_rights_claim',
    ],
  );
  return ReportCategory(
    code: ReportCategory._read_code(json['code']),
    label: json['label'] as String,
    showsEmergencyHint: json['shows_emergency_hint'] as bool,
    allowsImageRightsClaim: json['allows_image_rights_claim'] as bool,
  );
}

Map<String, dynamic> _$ReportCategoryToJson(ReportCategory instance) =>
    <String, dynamic>{
      'code': ?ReportCategory._write_code(instance.code),
      'label': instance.label,
      'shows_emergency_hint': instance.showsEmergencyHint,
      'allows_image_rights_claim': instance.allowsImageRightsClaim,
    };
