// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'attendance_summary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceSummaryResponse _$AttendanceSummaryResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'marked_count',
      'total_count',
      'phase',
      'check_off_opens_at',
      'check_off_closes_at',
      'recording_status',
    ],
    disallowNullValues: const [
      'marked_count',
      'total_count',
      'phase',
      'check_off_opens_at',
      'check_off_closes_at',
      'recording_status',
    ],
  );
  return AttendanceSummaryResponse(
    markedCount: AttendanceSummaryResponse._read_markedCount(
      json['marked_count'],
    ),
    totalCount: AttendanceSummaryResponse._read_totalCount(json['total_count']),
    phase: json['phase'] as String,
    checkOffOpensAt: AttendanceSummaryResponse._read_checkOffOpensAt(
      json['check_off_opens_at'],
    ),
    checkOffClosesAt: AttendanceSummaryResponse._read_checkOffClosesAt(
      json['check_off_closes_at'],
    ),
    recordingStatus: json['recording_status'] as String,
    additionalProperties:
        AttendanceSummaryResponse._extras(json, 'additional_properties') == null
        ? const {}
        : AttendanceSummaryResponse._readExtras(
            AttendanceSummaryResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$AttendanceSummaryResponseToJson(
  AttendanceSummaryResponse instance,
) => <String, dynamic>{
  'marked_count': ?AttendanceSummaryResponse._write_markedCount(
    instance.markedCount,
  ),
  'total_count': ?AttendanceSummaryResponse._write_totalCount(
    instance.totalCount,
  ),
  'phase': instance.phase,
  'check_off_opens_at': ?AttendanceSummaryResponse._write_checkOffOpensAt(
    instance.checkOffOpensAt,
  ),
  'check_off_closes_at': ?AttendanceSummaryResponse._write_checkOffClosesAt(
    instance.checkOffClosesAt,
  ),
  'recording_status': instance.recordingStatus,
};
