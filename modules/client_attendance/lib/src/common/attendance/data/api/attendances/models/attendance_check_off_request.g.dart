// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'attendance_check_off_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceCheckOffRequest _$AttendanceCheckOffRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'mark_user_ids',
      'unmark_user_ids',
      'confirm_qr_removal',
    ],
    requiredKeys: const ['mark_user_ids', 'unmark_user_ids'],
    disallowNullValues: const [
      'mark_user_ids',
      'unmark_user_ids',
      'confirm_qr_removal',
    ],
  );
  return AttendanceCheckOffRequest(
    markUserIds: (json['mark_user_ids'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    unmarkUserIds: (json['unmark_user_ids'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    confirmQrRemoval: json['confirm_qr_removal'] as bool?,
  );
}

Map<String, dynamic> _$AttendanceCheckOffRequestToJson(
  AttendanceCheckOffRequest instance,
) => <String, dynamic>{
  'mark_user_ids': instance.markUserIds,
  'unmark_user_ids': instance.unmarkUserIds,
  'confirm_qr_removal': ?instance.confirmQrRemoval,
};
