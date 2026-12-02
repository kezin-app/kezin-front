// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'attendance_me_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceMeResponse _$AttendanceMeResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['event_id', 'qr_window'],
    disallowNullValues: const ['event_id', 'qr_window'],
  );
  return AttendanceMeResponse(
    eventId: json['event_id'] as String,
    record: json['record'] == null
        ? null
        : AttendanceRecordInfo.fromJson(json['record'] as Map<String, dynamic>),
    qrWindow: AttendanceMeWindow.fromJson(
      json['qr_window'] as Map<String, dynamic>,
    ),
    additionalProperties:
        AttendanceMeResponse._extras(json, 'additional_properties') == null
        ? const {}
        : AttendanceMeResponse._readExtras(
            AttendanceMeResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$AttendanceMeResponseToJson(
  AttendanceMeResponse instance,
) => <String, dynamic>{
  'event_id': instance.eventId,
  'record': ?instance.record?.toJson(),
  'qr_window': instance.qrWindow.toJson(),
};
