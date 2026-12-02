// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'restriction_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RestrictionInput _$RestrictionInputFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['age_min', 'age_max', 'gender', 'justification'],
    disallowNullValues: const ['justification'],
  );
  return RestrictionInput(
    ageMin: RestrictionInput._read_ageMin(json['age_min']),
    ageMax: RestrictionInput._read_ageMax(json['age_max']),
    gender: json['gender'] as String?,
    justification: json['justification'] as String,
    additionalProperties:
        RestrictionInput._extras(json, 'additional_properties') == null
        ? const {}
        : RestrictionInput._readExtras(
            RestrictionInput._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$RestrictionInputToJson(RestrictionInput instance) =>
    <String, dynamic>{
      'age_min': RestrictionInput._write_ageMin(instance.ageMin),
      'age_max': RestrictionInput._write_ageMax(instance.ageMax),
      'gender': instance.gender,
      'justification': instance.justification,
    };
