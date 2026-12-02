// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'roster_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RosterItem _$RosterItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['participation_id', 'person', 'confirmation_status'],
    disallowNullValues: const [
      'participation_id',
      'person',
      'confirmation_status',
    ],
  );
  return RosterItem(
    participationId: json['participation_id'] as String,
    person: PersonRef.fromJson(json['person'] as Map<String, dynamic>),
    confirmationStatus: json['confirmation_status'] as String,
    additionalProperties:
        RosterItem._extras(json, 'additional_properties') == null
        ? const {}
        : RosterItem._readExtras(
            RosterItem._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$RosterItemToJson(RosterItem instance) =>
    <String, dynamic>{
      'participation_id': instance.participationId,
      'person': instance.person.toJson(),
      'confirmation_status': instance.confirmationStatus,
    };
