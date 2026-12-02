// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'attendance_scan_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceScanRequest _$AttendanceScanRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['token', 'join_and_check_in'],
    requiredKeys: const ['token', 'join_and_check_in'],
    disallowNullValues: const ['token', 'join_and_check_in'],
  );
  return AttendanceScanRequest(
    token: json['token'] as String,
    joinAndCheckIn: json['join_and_check_in'] as bool,
  );
}

Map<String, dynamic> _$AttendanceScanRequestToJson(
  AttendanceScanRequest instance,
) => <String, dynamic>{
  'token': instance.token,
  'join_and_check_in': instance.joinAndCheckIn,
};
