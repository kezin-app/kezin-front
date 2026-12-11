// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'author_image.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthorImage _$AuthorImageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['url'],
    disallowNullValues: const ['url'],
  );
  return AuthorImage(
    url: json['url'] as String,
    altText: json['alt_text'] as String?,
    additionalProperties:
        AuthorImage._extras(json, 'additional_properties') == null
        ? const {}
        : AuthorImage._readExtras(
            AuthorImage._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$AuthorImageToJson(AuthorImage instance) =>
    <String, dynamic>{'url': instance.url, 'alt_text': ?instance.altText};
