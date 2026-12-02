// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_warning.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventWarning _$EventWarningFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['code'],
    disallowNullValues: const ['code'],
  );
  return EventWarning(
    code: json['code'] as String,
    message: json['message'] as String?,
    additionalProperties:
        EventWarning._extras(json, 'additional_properties') == null
        ? const {}
        : EventWarning._readExtras(
            EventWarning._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventWarningToJson(EventWarning instance) =>
    <String, dynamic>{'code': instance.code, 'message': ?instance.message};
