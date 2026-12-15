// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_cancellation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventCancellation _$EventCancellationFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['cancelled_at'],
    disallowNullValues: const ['cancelled_at', 'reason_code', 'reason_label'],
  );
  return EventCancellation(
    cancelledAt: EventCancellation._read_cancelledAt(json['cancelled_at']),
    reasonCode: json['reason_code'] as String?,
    reasonLabel: json['reason_label'] as String?,
    reasonText: json['reason_text'] as String?,
    additionalProperties:
        EventCancellation._extras(json, 'additional_properties') == null
        ? const {}
        : EventCancellation._readExtras(
            EventCancellation._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventCancellationToJson(
  EventCancellation instance,
) => <String, dynamic>{
  'cancelled_at': ?EventCancellation._write_cancelledAt(instance.cancelledAt),
  'reason_code': ?instance.reasonCode,
  'reason_label': ?instance.reasonLabel,
  'reason_text': ?instance.reasonText,
};
