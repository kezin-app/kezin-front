// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'restriction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Restriction _$RestrictionFromJson(Map<String, dynamic> json) => Restriction(
  ageMin: Restriction._read_ageMin(json['age_min']),
  ageMax: Restriction._read_ageMax(json['age_max']),
  gender: json['gender'] as String?,
  justification: json['justification'] as String?,
  additionalProperties:
      Restriction._extras(json, 'additional_properties') == null
      ? const {}
      : Restriction._readExtras(
          Restriction._extras(json, 'additional_properties'),
        ),
);

Map<String, dynamic> _$RestrictionToJson(Restriction instance) =>
    <String, dynamic>{
      'age_min': ?Restriction._write_ageMin(instance.ageMin),
      'age_max': ?Restriction._write_ageMax(instance.ageMax),
      'gender': ?instance.gender,
      'justification': ?instance.justification,
    };
