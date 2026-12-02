// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'attendance_record_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceRecordInfo _$AttendanceRecordInfoFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['methods', 'recorded_at'],
    disallowNullValues: const ['methods', 'recorded_at'],
  );
  return AttendanceRecordInfo(
    methods: (json['methods'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    recordedAt: AttendanceRecordInfo._read_recordedAt(json['recorded_at']),
    additionalProperties:
        AttendanceRecordInfo._extras(json, 'additional_properties') == null
        ? const {}
        : AttendanceRecordInfo._readExtras(
            AttendanceRecordInfo._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$AttendanceRecordInfoToJson(
  AttendanceRecordInfo instance,
) => <String, dynamic>{
  'methods': instance.methods,
  'recorded_at': ?AttendanceRecordInfo._write_recordedAt(instance.recordedAt),
};
