// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'attributes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Attributes _$AttributesFromJson(Map<String, dynamic> json) => Attributes(
  skillLevel: json['skill_level'] as String?,
  equipment: json['equipment'] as String?,
  costOutside: json['cost_outside'] == null
      ? null
      : CostOutside.fromJson(json['cost_outside'] as Map<String, dynamic>),
  additionalProperties:
      Attributes._extras(json, 'additional_properties') == null
      ? const {}
      : Attributes._readExtras(
          Attributes._extras(json, 'additional_properties'),
        ),
);

Map<String, dynamic> _$AttributesToJson(Attributes instance) =>
    <String, dynamic>{
      'skill_level': ?instance.skillLevel,
      'equipment': ?instance.equipment,
      'cost_outside': ?instance.costOutside?.toJson(),
    };
