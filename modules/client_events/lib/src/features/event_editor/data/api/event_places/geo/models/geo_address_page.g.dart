// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'geo_address_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GeoAddressPage _$GeoAddressPageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return GeoAddressPage(
    items: (json['items'] as List<dynamic>)
        .map((e) => GeoAddressResult.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        GeoAddressPage._extras(json, 'additional_properties') == null
        ? const {}
        : GeoAddressPage._readExtras(
            GeoAddressPage._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$GeoAddressPageToJson(GeoAddressPage instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
