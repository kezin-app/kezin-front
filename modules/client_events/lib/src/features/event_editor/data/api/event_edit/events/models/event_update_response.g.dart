// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_update_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventUpdateResponse _$EventUpdateResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['outcome'],
    disallowNullValues: const ['outcome', 'participants_notified'],
  );
  return EventUpdateResponse(
    outcome: json['outcome'] as String,
    participantsNotified: json['participants_notified'] as bool?,
    additionalProperties:
        EventUpdateResponse._extras(json, 'additional_properties') == null
        ? const {}
        : EventUpdateResponse._readExtras(
            EventUpdateResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventUpdateResponseToJson(
  EventUpdateResponse instance,
) => <String, dynamic>{
  'outcome': instance.outcome,
  'participants_notified': ?instance.participantsNotified,
};
