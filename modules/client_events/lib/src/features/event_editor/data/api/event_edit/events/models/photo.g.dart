// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'photo.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Photo _$PhotoFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['url'],
    disallowNullValues: const ['url'],
  );
  return Photo(
    mediaId: json['media_id'] as String?,
    url: json['url'] as String,
    altText: json['alt_text'] as String?,
    additionalProperties: Photo._extras(json, 'additional_properties') == null
        ? const {}
        : Photo._readExtras(Photo._extras(json, 'additional_properties')),
  );
}

Map<String, dynamic> _$PhotoToJson(Photo instance) => <String, dynamic>{
  'media_id': ?instance.mediaId,
  'url': instance.url,
  'alt_text': ?instance.altText,
};
