// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'day_hours.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DayHours _$DayHoursFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['is_closed', 'intervals'],
    disallowNullValues: const ['date', 'is_closed', 'intervals'],
  );
  return DayHours(
    date: json['date'] as String?,
    isClosed: json['is_closed'] as bool,
    intervals: (json['intervals'] as List<dynamic>)
        .map((e) => TimeInterval.fromJson(e as Map<String, dynamic>))
        .toList(),
    note: json['note'] as String?,
    additionalProperties:
        DayHours._extras(json, 'additional_properties') == null
        ? const {}
        : DayHours._readExtras(DayHours._extras(json, 'additional_properties')),
  );
}

Map<String, dynamic> _$DayHoursToJson(DayHours instance) => <String, dynamic>{
  'date': ?instance.date,
  'is_closed': instance.isClosed,
  'intervals': instance.intervals.map((e) => e.toJson()).toList(),
  'note': ?instance.note,
};
