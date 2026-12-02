// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_ref.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventRef _$EventRefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'event_id',
      'title',
      'type',
      'state',
      'start_at',
      'end_at',
    ],
    disallowNullValues: const ['event_id', 'title', 'start_at', 'end_at'],
  );
  return EventRef(
    eventId: json['event_id'] as String,
    title: json['title'] as String,
    type: EventRef._read_type(json['type']),
    state: EventRef._read_state(json['state']),
    startAt: EventRef._read_startAt(json['start_at']),
    endAt: EventRef._read_endAt(json['end_at']),
    additionalProperties:
        EventRef._extras(json, 'additional_properties') == null
        ? const {}
        : EventRef._readExtras(EventRef._extras(json, 'additional_properties')),
  );
}

Map<String, dynamic> _$EventRefToJson(EventRef instance) => <String, dynamic>{
  'event_id': instance.eventId,
  'title': instance.title,
  'type': EventRef._write_type(instance.type),
  'state': EventRef._write_state(instance.state),
  'start_at': ?EventRef._write_startAt(instance.startAt),
  'end_at': ?EventRef._write_endAt(instance.endAt),
};
