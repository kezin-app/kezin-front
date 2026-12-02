// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'address.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Address _$AddressFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['text', 'point'],
    disallowNullValues: const ['text', 'point'],
  );
  return Address(
    text: json['text'] as String,
    point: GeoPoint.fromJson(json['point'] as Map<String, dynamic>),
    additionalProperties: Address._extras(json, 'additional_properties') == null
        ? const {}
        : Address._readExtras(Address._extras(json, 'additional_properties')),
  );
}

Map<String, dynamic> _$AddressToJson(Address instance) => <String, dynamic>{
  'text': instance.text,
  'point': instance.point.toJson(),
};
