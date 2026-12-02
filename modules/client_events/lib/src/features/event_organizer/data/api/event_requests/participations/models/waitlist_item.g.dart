// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'waitlist_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WaitlistItem _$WaitlistItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['waitlist_entry_id', 'position', 'person'],
    disallowNullValues: const ['waitlist_entry_id', 'position', 'person'],
  );
  return WaitlistItem(
    waitlistEntryId: json['waitlist_entry_id'] as String,
    position: WaitlistItem._read_position(json['position']),
    person: PersonRef.fromJson(json['person'] as Map<String, dynamic>),
    isPriority: json['is_priority'] as bool?,
    additionalProperties:
        WaitlistItem._extras(json, 'additional_properties') == null
        ? const {}
        : WaitlistItem._readExtras(
            WaitlistItem._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$WaitlistItemToJson(WaitlistItem instance) =>
    <String, dynamic>{
      'waitlist_entry_id': instance.waitlistEntryId,
      'position': ?WaitlistItem._write_position(instance.position),
      'person': instance.person.toJson(),
      'is_priority': ?instance.isPriority,
    };
