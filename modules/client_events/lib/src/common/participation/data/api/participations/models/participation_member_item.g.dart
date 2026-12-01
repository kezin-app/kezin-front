// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'participation_member_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParticipationMemberItem _$ParticipationMemberItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['person'],
    disallowNullValues: const ['person', 'is_organizer'],
  );
  return ParticipationMemberItem(
    person: PersonRef.fromJson(json['person'] as Map<String, dynamic>),
    isOrganizer: json['is_organizer'] as bool?,
    additionalProperties:
        ParticipationMemberItem._extras(json, 'additional_properties') == null
        ? const {}
        : ParticipationMemberItem._readExtras(
            ParticipationMemberItem._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$ParticipationMemberItemToJson(
  ParticipationMemberItem instance,
) => <String, dynamic>{
  'person': instance.person.toJson(),
  'is_organizer': ?instance.isOrganizer,
};
