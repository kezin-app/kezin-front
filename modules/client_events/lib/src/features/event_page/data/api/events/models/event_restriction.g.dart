// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_restriction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventRestriction _$EventRestrictionFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['label'],
    disallowNullValues: const ['label', 'justification_text'],
  );
  return EventRestriction(
    label: json['label'] as String,
    justificationText: json['justification_text'] as String?,
    additionalProperties:
        EventRestriction._extras(json, 'additional_properties') == null
        ? const {}
        : EventRestriction._readExtras(
            EventRestriction._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventRestrictionToJson(EventRestriction instance) =>
    <String, dynamic>{
      'label': instance.label,
      'justification_text': ?instance.justificationText,
    };
