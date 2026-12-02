// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'join_request_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JoinRequestItem _$JoinRequestItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['participation_id', 'person'],
    disallowNullValues: const ['participation_id', 'person'],
  );
  return JoinRequestItem(
    participationId: json['participation_id'] as String,
    person: PersonRef.fromJson(json['person'] as Map<String, dynamic>),
    requestedAt: json['requested_at'] as String?,
    additionalProperties:
        JoinRequestItem._extras(json, 'additional_properties') == null
        ? const {}
        : JoinRequestItem._readExtras(
            JoinRequestItem._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$JoinRequestItemToJson(JoinRequestItem instance) =>
    <String, dynamic>{
      'participation_id': instance.participationId,
      'person': instance.person.toJson(),
      'requested_at': ?instance.requestedAt,
    };
