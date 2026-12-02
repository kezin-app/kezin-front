// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'attendance_qr_code_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceQrCodeResponse _$AttendanceQrCodeResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'token',
      'valid_from',
      'valid_to',
      'state',
      'participant_records_count',
      'participants_count',
    ],
    disallowNullValues: const [
      'token',
      'valid_from',
      'valid_to',
      'state',
      'participant_records_count',
      'participants_count',
    ],
  );
  return AttendanceQrCodeResponse(
    token: json['token'] as String,
    validFrom: AttendanceQrCodeResponse._read_validFrom(json['valid_from']),
    validTo: AttendanceQrCodeResponse._read_validTo(json['valid_to']),
    state: json['state'] as String,
    participantRecordsCount:
        AttendanceQrCodeResponse._read_participantRecordsCount(
          json['participant_records_count'],
        ),
    participantsCount: AttendanceQrCodeResponse._read_participantsCount(
      json['participants_count'],
    ),
    additionalProperties:
        AttendanceQrCodeResponse._extras(json, 'additional_properties') == null
        ? const {}
        : AttendanceQrCodeResponse._readExtras(
            AttendanceQrCodeResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$AttendanceQrCodeResponseToJson(
  AttendanceQrCodeResponse instance,
) => <String, dynamic>{
  'token': instance.token,
  'valid_from': ?AttendanceQrCodeResponse._write_validFrom(instance.validFrom),
  'valid_to': ?AttendanceQrCodeResponse._write_validTo(instance.validTo),
  'state': instance.state,
  'participant_records_count':
      ?AttendanceQrCodeResponse._write_participantRecordsCount(
        instance.participantRecordsCount,
      ),
  'participants_count': ?AttendanceQrCodeResponse._write_participantsCount(
    instance.participantsCount,
  ),
};
