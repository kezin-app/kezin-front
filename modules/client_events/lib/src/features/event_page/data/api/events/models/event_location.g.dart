// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_location.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventLocation _$EventLocationFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['address'],
    disallowNullValues: const ['address', 'city'],
  );
  return EventLocation(
    address: Address.fromJson(json['address'] as Map<String, dynamic>),
    city: json['city'] == null
        ? null
        : CatalogItem.fromJson(json['city'] as Map<String, dynamic>),
    district: json['district'] == null
        ? null
        : CatalogItem.fromJson(json['district'] as Map<String, dynamic>),
    place: json['place'] == null
        ? null
        : EventPlaceCard.fromJson(json['place'] as Map<String, dynamic>),
    additionalProperties:
        EventLocation._extras(json, 'additional_properties') == null
        ? const {}
        : EventLocation._readExtras(
            EventLocation._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventLocationToJson(EventLocation instance) =>
    <String, dynamic>{
      'address': instance.address.toJson(),
      'city': ?instance.city?.toJson(),
      'district': ?instance.district?.toJson(),
      'place': ?instance.place?.toJson(),
    };
