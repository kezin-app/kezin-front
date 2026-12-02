// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'attendance_scan_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceScanResponse _$AttendanceScanResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['result'],
    disallowNullValues: const ['result'],
  );
  return AttendanceScanResponse(
    result: json['result'] as String,
    record: json['record'] == null
        ? null
        : AttendanceRecordInfo.fromJson(json['record'] as Map<String, dynamic>),
    additionalProperties:
        AttendanceScanResponse._extras(json, 'additional_properties') == null
        ? const {}
        : AttendanceScanResponse._readExtras(
            AttendanceScanResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$AttendanceScanResponseToJson(
  AttendanceScanResponse instance,
) => <String, dynamic>{
  'result': instance.result,
  'record': ?instance.record?.toJson(),
};
