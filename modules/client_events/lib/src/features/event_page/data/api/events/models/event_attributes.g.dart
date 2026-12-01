// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_attributes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventAttributes _$EventAttributesFromJson(Map<String, dynamic> json) =>
    EventAttributes(
      skillLevel: json['skill_level'] as String?,
      equipment: json['equipment'] as String?,
      costOutside: json['cost_outside'] == null
          ? null
          : EventCostOutside.fromJson(
              json['cost_outside'] as Map<String, dynamic>,
            ),
      additionalProperties:
          EventAttributes._extras(json, 'additional_properties') == null
          ? const {}
          : EventAttributes._readExtras(
              EventAttributes._extras(json, 'additional_properties'),
            ),
    );

Map<String, dynamic> _$EventAttributesToJson(EventAttributes instance) =>
    <String, dynamic>{
      'skill_level': ?instance.skillLevel,
      'equipment': ?instance.equipment,
      'cost_outside': ?instance.costOutside?.toJson(),
    };
