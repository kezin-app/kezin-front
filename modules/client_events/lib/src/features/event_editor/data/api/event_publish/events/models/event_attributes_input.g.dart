// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_attributes_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventAttributesInput _$EventAttributesInputFromJson(
  Map<String, dynamic> json,
) => EventAttributesInput(
  skillLevel: json['skill_level'] as String?,
  equipment: json['equipment'] as String?,
  costOutside: json['cost_outside'] == null
      ? null
      : EventCostOutsideInput.fromJson(
          json['cost_outside'] as Map<String, dynamic>,
        ),
  additionalProperties:
      EventAttributesInput._extras(json, 'additional_properties') == null
      ? const {}
      : EventAttributesInput._readExtras(
          EventAttributesInput._extras(json, 'additional_properties'),
        ),
);

Map<String, dynamic> _$EventAttributesInputToJson(
  EventAttributesInput instance,
) => <String, dynamic>{
  'skill_level': ?instance.skillLevel,
  'equipment': ?instance.equipment,
  'cost_outside': ?instance.costOutside?.toJson(),
};
