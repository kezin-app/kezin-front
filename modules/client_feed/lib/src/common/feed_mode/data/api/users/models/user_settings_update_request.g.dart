// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_settings_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserSettingsUpdateRequest _$UserSettingsUpdateRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['feed_mode']);
  return UserSettingsUpdateRequest(
    feedMode: json['feed_mode'] as String?,
    additionalProperties:
        UserSettingsUpdateRequest._extras(json, 'additional_properties') == null
        ? const {}
        : UserSettingsUpdateRequest._readExtras(
            UserSettingsUpdateRequest._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$UserSettingsUpdateRequestToJson(
  UserSettingsUpdateRequest instance,
) => <String, dynamic>{'feed_mode': ?instance.feedMode};
