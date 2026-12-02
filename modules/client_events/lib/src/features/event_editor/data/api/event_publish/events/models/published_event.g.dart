// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'published_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublishedEvent _$PublishedEventFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['event_id', 'state'],
    disallowNullValues: const ['event_id', 'state'],
  );
  return PublishedEvent(
    eventId: json['event_id'] as String,
    state: json['state'] as String,
    additionalProperties:
        PublishedEvent._extras(json, 'additional_properties') == null
        ? const {}
        : PublishedEvent._readExtras(
            PublishedEvent._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$PublishedEventToJson(PublishedEvent instance) =>
    <String, dynamic>{'event_id': instance.eventId, 'state': instance.state};
