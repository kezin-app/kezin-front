// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_author_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventAuthorProfile _$EventAuthorProfileFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['display_name', 'stats'],
    disallowNullValues: const ['display_name', 'is_commercial', 'stats'],
  );
  return EventAuthorProfile(
    displayName: json['display_name'] as String,
    avatar: json['avatar'] == null
        ? null
        : AuthorImage.fromJson(json['avatar'] as Map<String, dynamic>),
    isCommercial: json['is_commercial'] as bool?,
    stats: AuthorStats.fromJson(json['stats'] as Map<String, dynamic>),
    additionalProperties:
        EventAuthorProfile._extras(json, 'additional_properties') == null
        ? const {}
        : EventAuthorProfile._readExtras(
            EventAuthorProfile._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventAuthorProfileToJson(EventAuthorProfile instance) =>
    <String, dynamic>{
      'display_name': instance.displayName,
      'avatar': ?instance.avatar?.toJson(),
      'is_commercial': ?instance.isCommercial,
      'stats': instance.stats.toJson(),
    };
