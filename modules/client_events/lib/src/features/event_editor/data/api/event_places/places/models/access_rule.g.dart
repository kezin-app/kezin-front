// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'access_rule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AccessRule _$AccessRuleFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['pass_required']);
  return AccessRule(
    seasonText: json['season_text'] as String?,
    entryText: json['entry_text'] as String?,
    passRequired: json['pass_required'] as bool?,
    additionalProperties:
        AccessRule._extras(json, 'additional_properties') == null
        ? const {}
        : AccessRule._readExtras(
            AccessRule._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$AccessRuleToJson(AccessRule instance) =>
    <String, dynamic>{
      'season_text': ?instance.seasonText,
      'entry_text': ?instance.entryText,
      'pass_required': ?instance.passRequired,
    };
