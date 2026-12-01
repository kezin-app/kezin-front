// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'weekly_hours.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WeeklyHours _$WeeklyHoursFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ],
  );
  return WeeklyHours(
    monday: (json['monday'] as List<dynamic>?)
        ?.map((e) => TimeInterval.fromJson(e as Map<String, dynamic>))
        .toList(),
    tuesday: (json['tuesday'] as List<dynamic>?)
        ?.map((e) => TimeInterval.fromJson(e as Map<String, dynamic>))
        .toList(),
    wednesday: (json['wednesday'] as List<dynamic>?)
        ?.map((e) => TimeInterval.fromJson(e as Map<String, dynamic>))
        .toList(),
    thursday: (json['thursday'] as List<dynamic>?)
        ?.map((e) => TimeInterval.fromJson(e as Map<String, dynamic>))
        .toList(),
    friday: (json['friday'] as List<dynamic>?)
        ?.map((e) => TimeInterval.fromJson(e as Map<String, dynamic>))
        .toList(),
    saturday: (json['saturday'] as List<dynamic>?)
        ?.map((e) => TimeInterval.fromJson(e as Map<String, dynamic>))
        .toList(),
    sunday: (json['sunday'] as List<dynamic>?)
        ?.map((e) => TimeInterval.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        WeeklyHours._extras(json, 'additional_properties') == null
        ? const {}
        : WeeklyHours._readExtras(
            WeeklyHours._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$WeeklyHoursToJson(WeeklyHours instance) =>
    <String, dynamic>{
      'monday': ?instance.monday?.map((e) => e.toJson()).toList(),
      'tuesday': ?instance.tuesday?.map((e) => e.toJson()).toList(),
      'wednesday': ?instance.wednesday?.map((e) => e.toJson()).toList(),
      'thursday': ?instance.thursday?.map((e) => e.toJson()).toList(),
      'friday': ?instance.friday?.map((e) => e.toJson()).toList(),
      'saturday': ?instance.saturday?.map((e) => e.toJson()).toList(),
      'sunday': ?instance.sunday?.map((e) => e.toJson()).toList(),
    };
