// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'participation_confirmation_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParticipationConfirmationInfo _$ParticipationConfirmationInfoFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['status'],
    disallowNullValues: const ['status'],
  );
  return ParticipationConfirmationInfo(
    status: json['status'] as String,
    confirmedAt: ParticipationConfirmationInfo._read_confirmedAt(
      json['confirmed_at'],
    ),
    source: json['source'] as String?,
    resetAt: ParticipationConfirmationInfo._read_resetAt(json['reset_at']),
    additionalProperties:
        ParticipationConfirmationInfo._extras(json, 'additional_properties') ==
            null
        ? const {}
        : ParticipationConfirmationInfo._readExtras(
            ParticipationConfirmationInfo._extras(
              json,
              'additional_properties',
            ),
          ),
  );
}

Map<String, dynamic> _$ParticipationConfirmationInfoToJson(
  ParticipationConfirmationInfo instance,
) => <String, dynamic>{
  'status': instance.status,
  'confirmed_at': ?ParticipationConfirmationInfo._write_confirmedAt(
    instance.confirmedAt,
  ),
  'source': ?instance.source,
  'reset_at': ?ParticipationConfirmationInfo._write_resetAt(instance.resetAt),
};
