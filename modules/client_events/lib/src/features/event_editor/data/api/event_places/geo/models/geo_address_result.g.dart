// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'geo_address_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GeoAddressResult _$GeoAddressResultFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['label', 'address'],
    disallowNullValues: const ['label', 'kind', 'address'],
  );
  return GeoAddressResult(
    label: json['label'] as String,
    kind: json['kind'] as String?,
    address: Address.fromJson(json['address'] as Map<String, dynamic>),
    additionalProperties:
        GeoAddressResult._extras(json, 'additional_properties') == null
        ? const {}
        : GeoAddressResult._readExtras(
            GeoAddressResult._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$GeoAddressResultToJson(GeoAddressResult instance) =>
    <String, dynamic>{
      'label': instance.label,
      'kind': ?instance.kind,
      'address': instance.address.toJson(),
    };
