// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'media_image.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaImage _$MediaImageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['url'],
    disallowNullValues: const ['url'],
  );
  return MediaImage(
    url: json['url'] as String,
    additionalProperties:
        MediaImage._extras(json, 'additional_properties') == null
        ? const {}
        : MediaImage._readExtras(
            MediaImage._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$MediaImageToJson(MediaImage instance) =>
    <String, dynamic>{'url': instance.url};
