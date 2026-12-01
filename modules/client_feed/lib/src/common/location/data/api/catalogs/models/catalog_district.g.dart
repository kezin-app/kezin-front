// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'catalog_district.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogDistrict _$CatalogDistrictFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'city_id', 'slug', 'name', 'center'],
    disallowNullValues: const ['id', 'city_id', 'slug', 'name', 'center'],
  );
  return CatalogDistrict(
    id: json['id'] as String,
    cityId: json['city_id'] as String,
    slug: json['slug'] as String,
    name: json['name'] as String,
    center: GeoPoint.fromJson(json['center'] as Map<String, dynamic>),
    additionalProperties:
        CatalogDistrict._extras(json, 'additional_properties') == null
        ? const {}
        : CatalogDistrict._readExtras(
            CatalogDistrict._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$CatalogDistrictToJson(CatalogDistrict instance) =>
    <String, dynamic>{
      'id': instance.id,
      'city_id': instance.cityId,
      'slug': instance.slug,
      'name': instance.name,
      'center': instance.center.toJson(),
    };
