// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'time_interval.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TimeInterval _$TimeIntervalFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['opens', 'closes'],
    disallowNullValues: const ['opens', 'closes'],
  );
  return TimeInterval(
    opens: json['opens'] as String,
    closes: json['closes'] as String,
    additionalProperties:
        TimeInterval._extras(json, 'additional_properties') == null
        ? const {}
        : TimeInterval._readExtras(
            TimeInterval._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$TimeIntervalToJson(TimeInterval instance) =>
    <String, dynamic>{'opens': instance.opens, 'closes': instance.closes};
