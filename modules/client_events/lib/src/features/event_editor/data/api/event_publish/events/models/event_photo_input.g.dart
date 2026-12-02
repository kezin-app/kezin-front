// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_photo_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventPhotoInput _$EventPhotoInputFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['media_id', 'alt_text'],
    disallowNullValues: const ['media_id', 'alt_text'],
  );
  return EventPhotoInput(
    mediaId: json['media_id'] as String,
    altText: json['alt_text'] as String,
    additionalProperties:
        EventPhotoInput._extras(json, 'additional_properties') == null
        ? const {}
        : EventPhotoInput._readExtras(
            EventPhotoInput._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventPhotoInputToJson(EventPhotoInput instance) =>
    <String, dynamic>{
      'media_id': instance.mediaId,
      'alt_text': instance.altText,
    };
