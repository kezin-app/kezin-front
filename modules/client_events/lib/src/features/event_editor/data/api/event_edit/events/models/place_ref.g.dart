// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'place_ref.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaceRef _$PlaceRefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['place_id', 'name'],
    disallowNullValues: const ['place_id', 'name'],
  );
  return PlaceRef(
    placeId: json['place_id'] as String,
    name: json['name'] as String,
    additionalProperties:
        PlaceRef._extras(json, 'additional_properties') == null
        ? const {}
        : PlaceRef._readExtras(PlaceRef._extras(json, 'additional_properties')),
  );
}

Map<String, dynamic> _$PlaceRefToJson(PlaceRef instance) => <String, dynamic>{
  'place_id': instance.placeId,
  'name': instance.name,
};
