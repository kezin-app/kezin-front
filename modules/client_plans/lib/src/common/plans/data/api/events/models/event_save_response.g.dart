// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_save_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventSaveResponse _$EventSaveResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['event_id', 'is_saved'],
    disallowNullValues: const ['event_id', 'is_saved'],
  );
  return EventSaveResponse(
    eventId: json['event_id'] as String,
    isSaved: json['is_saved'] as bool,
    additionalProperties:
        EventSaveResponse._extras(json, 'additional_properties') == null
        ? const {}
        : EventSaveResponse._readExtras(
            EventSaveResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventSaveResponseToJson(EventSaveResponse instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'is_saved': instance.isSaved,
    };
