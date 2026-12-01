// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'place_card.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaceCard _$PlaceCardFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['place_id', 'name'],
    disallowNullValues: const ['place_id', 'name', 'upcoming_events_count'],
  );
  return PlaceCard(
    placeId: json['place_id'] as String,
    name: json['name'] as String,
    kindLabel: json['kind_label'] as String?,
    cover: json['cover'] == null
        ? null
        : MediaImage.fromJson(json['cover'] as Map<String, dynamic>),
    address: json['address'] == null
        ? null
        : Address.fromJson(json['address'] as Map<String, dynamic>),
    shortDescription: json['short_description'] as String?,
    upcomingEventsCount: PlaceCard._read_upcomingEventsCount(
      json['upcoming_events_count'],
    ),
    additionalProperties:
        PlaceCard._extras(json, 'additional_properties') == null
        ? const {}
        : PlaceCard._readExtras(
            PlaceCard._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$PlaceCardToJson(PlaceCard instance) => <String, dynamic>{
  'place_id': instance.placeId,
  'name': instance.name,
  'kind_label': ?instance.kindLabel,
  'cover': ?instance.cover?.toJson(),
  'address': ?instance.address?.toJson(),
  'short_description': ?instance.shortDescription,
  'upcoming_events_count': ?PlaceCard._write_upcomingEventsCount(
    instance.upcomingEventsCount,
  ),
};
