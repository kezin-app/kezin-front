// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'photo_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PhotoInput _$PhotoInputFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['media_id', 'alt_text'],
    disallowNullValues: const ['media_id', 'alt_text'],
  );
  return PhotoInput(
    mediaId: json['media_id'] as String,
    altText: json['alt_text'] as String,
    additionalProperties:
        PhotoInput._extras(json, 'additional_properties') == null
        ? const {}
        : PhotoInput._readExtras(
            PhotoInput._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$PhotoInputToJson(PhotoInput instance) =>
    <String, dynamic>{
      'media_id': instance.mediaId,
      'alt_text': instance.altText,
    };
