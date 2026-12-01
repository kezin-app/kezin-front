// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_settings_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserSettingsResponse _$UserSettingsResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['feed_mode'],
    disallowNullValues: const ['feed_mode'],
  );
  return UserSettingsResponse(
    feedMode: json['feed_mode'] as String,
    additionalProperties:
        UserSettingsResponse._extras(json, 'additional_properties') == null
        ? const {}
        : UserSettingsResponse._readExtras(
            UserSettingsResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$UserSettingsResponseToJson(
  UserSettingsResponse instance,
) => <String, dynamic>{'feed_mode': instance.feedMode};
