// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_cancel_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventCancelResponse _$EventCancelResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['counted_in_reputation'],
    disallowNullValues: const ['counted_in_reputation'],
  );
  return EventCancelResponse(
    countedInReputation: json['counted_in_reputation'] as bool,
    additionalProperties:
        EventCancelResponse._extras(json, 'additional_properties') == null
        ? const {}
        : EventCancelResponse._readExtras(
            EventCancelResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventCancelResponseToJson(
  EventCancelResponse instance,
) => <String, dynamic>{'counted_in_reputation': instance.countedInReputation};
