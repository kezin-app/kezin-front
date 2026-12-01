// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_meeting_point.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventMeetingPoint _$EventMeetingPointFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['address'],
    disallowNullValues: const ['address'],
  );
  return EventMeetingPoint(
    address: Address.fromJson(json['address'] as Map<String, dynamic>),
    note: json['note'] as String?,
    additionalProperties:
        EventMeetingPoint._extras(json, 'additional_properties') == null
        ? const {}
        : EventMeetingPoint._readExtras(
            EventMeetingPoint._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventMeetingPointToJson(EventMeetingPoint instance) =>
    <String, dynamic>{
      'address': instance.address.toJson(),
      'note': ?instance.note,
    };
