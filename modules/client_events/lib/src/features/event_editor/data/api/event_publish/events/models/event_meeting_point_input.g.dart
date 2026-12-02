// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_meeting_point_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventMeetingPointInput _$EventMeetingPointInputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['address', 'note'],
    disallowNullValues: const ['address'],
  );
  return EventMeetingPointInput(
    address: Address.fromJson(json['address'] as Map<String, dynamic>),
    note: json['note'] as String?,
    additionalProperties:
        EventMeetingPointInput._extras(json, 'additional_properties') == null
        ? const {}
        : EventMeetingPointInput._readExtras(
            EventMeetingPointInput._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventMeetingPointInputToJson(
  EventMeetingPointInput instance,
) => <String, dynamic>{
  'address': instance.address.toJson(),
  'note': instance.note,
};
