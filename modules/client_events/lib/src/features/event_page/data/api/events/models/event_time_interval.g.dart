// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_time_interval.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventTimeInterval _$EventTimeIntervalFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['opens', 'closes'],
    disallowNullValues: const ['opens', 'closes'],
  );
  return EventTimeInterval(
    opens: json['opens'] as String,
    closes: json['closes'] as String,
    additionalProperties:
        EventTimeInterval._extras(json, 'additional_properties') == null
        ? const {}
        : EventTimeInterval._readExtras(
            EventTimeInterval._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventTimeIntervalToJson(EventTimeInterval instance) =>
    <String, dynamic>{'opens': instance.opens, 'closes': instance.closes};
