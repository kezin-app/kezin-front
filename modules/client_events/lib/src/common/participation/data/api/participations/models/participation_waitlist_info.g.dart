// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'participation_waitlist_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParticipationWaitlistInfo _$ParticipationWaitlistInfoFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['waitlist_entry_id', 'position'],
    disallowNullValues: const ['waitlist_entry_id', 'position', 'joined_at'],
  );
  return ParticipationWaitlistInfo(
    waitlistEntryId: json['waitlist_entry_id'] as String,
    position: ParticipationWaitlistInfo._read_position(json['position']),
    joinedAt: ParticipationWaitlistInfo._read_joinedAt(json['joined_at']),
    additionalProperties:
        ParticipationWaitlistInfo._extras(json, 'additional_properties') == null
        ? const {}
        : ParticipationWaitlistInfo._readExtras(
            ParticipationWaitlistInfo._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$ParticipationWaitlistInfoToJson(
  ParticipationWaitlistInfo instance,
) => <String, dynamic>{
  'waitlist_entry_id': instance.waitlistEntryId,
  'position': ?ParticipationWaitlistInfo._write_position(instance.position),
  'joined_at': ?ParticipationWaitlistInfo._write_joinedAt(instance.joinedAt),
};
