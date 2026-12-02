// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'geo_point.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GeoPoint _$GeoPointFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['lat', 'lng'],
    disallowNullValues: const ['lat', 'lng'],
  );
  return GeoPoint(
    lat: json['lat'] as num,
    lng: json['lng'] as num,
    additionalProperties:
        GeoPoint._extras(json, 'additional_properties') == null
        ? const {}
        : GeoPoint._readExtras(GeoPoint._extras(json, 'additional_properties')),
  );
}

Map<String, dynamic> _$GeoPointToJson(GeoPoint instance) => <String, dynamic>{
  'lat': instance.lat,
  'lng': instance.lng,
};
