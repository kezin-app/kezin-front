// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'attributes_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttributesInput _$AttributesInputFromJson(Map<String, dynamic> json) =>
    AttributesInput(
      skillLevel: json['skill_level'] as String?,
      equipment: json['equipment'] as String?,
      additionalProperties:
          AttributesInput._extras(json, 'additional_properties') == null
          ? const {}
          : AttributesInput._readExtras(
              AttributesInput._extras(json, 'additional_properties'),
            ),
    );

Map<String, dynamic> _$AttributesInputToJson(AttributesInput instance) =>
    <String, dynamic>{
      'skill_level': ?instance.skillLevel,
      'equipment': ?instance.equipment,
    };
