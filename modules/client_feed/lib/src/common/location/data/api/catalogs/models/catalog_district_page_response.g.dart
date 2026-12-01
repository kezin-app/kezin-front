// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'catalog_district_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogDistrictPageResponse _$CatalogDistrictPageResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['items', 'pagination'],
    disallowNullValues: const ['items', 'pagination'],
  );
  return CatalogDistrictPageResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => CatalogDistrict.fromJson(e as Map<String, dynamic>))
        .toList(),
    pagination: PaginationMeta.fromJson(
      json['pagination'] as Map<String, dynamic>,
    ),
    additionalProperties:
        CatalogDistrictPageResponse._extras(json, 'additional_properties') ==
            null
        ? const {}
        : CatalogDistrictPageResponse._readExtras(
            CatalogDistrictPageResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$CatalogDistrictPageResponseToJson(
  CatalogDistrictPageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'pagination': instance.pagination.toJson(),
};
