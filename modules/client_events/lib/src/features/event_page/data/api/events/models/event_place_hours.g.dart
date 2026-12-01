// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_place_hours.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventPlaceHours _$EventPlaceHoursFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['date', 'is_closed'],
    disallowNullValues: const [
      'date',
      'is_closed',
      'intervals',
      'availability',
    ],
  );
  return EventPlaceHours(
    date: json['date'] as String,
    isClosed: json['is_closed'] as bool,
    intervals: (json['intervals'] as List<dynamic>?)
        ?.map((e) => EventTimeInterval.fromJson(e as Map<String, dynamic>))
        .toList(),
    accessNote: json['access_note'] as String?,
    availability: json['availability'] as String?,
    checkedAt: json['checked_at'] as String?,
    additionalProperties:
        EventPlaceHours._extras(json, 'additional_properties') == null
        ? const {}
        : EventPlaceHours._readExtras(
            EventPlaceHours._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventPlaceHoursToJson(EventPlaceHours instance) =>
    <String, dynamic>{
      'date': instance.date,
      'is_closed': instance.isClosed,
      'intervals': ?instance.intervals?.map((e) => e.toJson()).toList(),
      'access_note': ?instance.accessNote,
      'availability': ?instance.availability,
      'checked_at': ?instance.checkedAt,
    };
