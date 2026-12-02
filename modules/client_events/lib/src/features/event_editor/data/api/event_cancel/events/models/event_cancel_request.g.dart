// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_cancel_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventCancelRequest _$EventCancelRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['reason_code', 'reason_text'],
    disallowNullValues: const ['reason_code'],
  );
  return EventCancelRequest(
    reasonCode: json['reason_code'] as String,
    reasonText: json['reason_text'] as String?,
    additionalProperties:
        EventCancelRequest._extras(json, 'additional_properties') == null
        ? const {}
        : EventCancelRequest._readExtras(
            EventCancelRequest._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventCancelRequestToJson(EventCancelRequest instance) =>
    <String, dynamic>{
      'reason_code': instance.reasonCode,
      'reason_text': instance.reasonText,
    };
