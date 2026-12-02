// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_restriction_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventRestrictionInput _$EventRestrictionInputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['age_min', 'age_max', 'gender', 'justification'],
    disallowNullValues: const ['justification'],
  );
  return EventRestrictionInput(
    ageMin: EventRestrictionInput._read_ageMin(json['age_min']),
    ageMax: EventRestrictionInput._read_ageMax(json['age_max']),
    gender: json['gender'] as String?,
    justification: json['justification'] as String,
    additionalProperties:
        EventRestrictionInput._extras(json, 'additional_properties') == null
        ? const {}
        : EventRestrictionInput._readExtras(
            EventRestrictionInput._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventRestrictionInputToJson(
  EventRestrictionInput instance,
) => <String, dynamic>{
  'age_min': EventRestrictionInput._write_ageMin(instance.ageMin),
  'age_max': EventRestrictionInput._write_ageMax(instance.ageMax),
  'gender': instance.gender,
  'justification': instance.justification,
};
