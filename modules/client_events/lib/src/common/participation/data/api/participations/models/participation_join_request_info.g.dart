// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'participation_join_request_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParticipationJoinRequestInfo _$ParticipationJoinRequestInfoFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['requested_at'],
    disallowNullValues: const ['requested_at'],
  );
  return ParticipationJoinRequestInfo(
    requestedAt: ParticipationJoinRequestInfo._read_requestedAt(
      json['requested_at'],
    ),
    decision: json['decision'] as String?,
    decidedAt: ParticipationJoinRequestInfo._read_decidedAt(json['decided_at']),
    expiryReason: json['expiry_reason'] as String?,
    additionalProperties:
        ParticipationJoinRequestInfo._extras(json, 'additional_properties') ==
            null
        ? const {}
        : ParticipationJoinRequestInfo._readExtras(
            ParticipationJoinRequestInfo._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$ParticipationJoinRequestInfoToJson(
  ParticipationJoinRequestInfo instance,
) => <String, dynamic>{
  'requested_at': ?ParticipationJoinRequestInfo._write_requestedAt(
    instance.requestedAt,
  ),
  'decision': ?instance.decision,
  'decided_at': ?ParticipationJoinRequestInfo._write_decidedAt(
    instance.decidedAt,
  ),
  'expiry_reason': ?instance.expiryReason,
};
