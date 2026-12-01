// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'place_card.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaceCard _$PlaceCardFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['place_id', 'name', 'kind', 'address'],
    disallowNullValues: const [
      'place_id',
      'name',
      'kind',
      'address',
      'upcoming_events_count',
    ],
  );
  return PlaceCard(
    placeId: json['place_id'] as String,
    name: json['name'] as String,
    kind: json['kind'] as String,
    kindLabel: json['kind_label'] as String?,
    cover: json['cover'] == null
        ? null
        : MediaImage.fromJson(json['cover'] as Map<String, dynamic>),
    district: json['district'] == null
        ? null
        : CatalogItem.fromJson(json['district'] as Map<String, dynamic>),
    address: Address.fromJson(json['address'] as Map<String, dynamic>),
    shortDescription: json['short_description'] as String?,
    hoursOnDate: json['hours_on_date'] == null
        ? null
        : DayHours.fromJson(json['hours_on_date'] as Map<String, dynamic>),
    access: json['access'] == null
        ? null
        : AccessRule.fromJson(json['access'] as Map<String, dynamic>),
    availability: json['availability'] as String?,
    checkedAt: json['checked_at'] as String?,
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
  'kind': instance.kind,
  'kind_label': ?instance.kindLabel,
  'cover': ?instance.cover?.toJson(),
  'district': ?instance.district?.toJson(),
  'address': instance.address.toJson(),
  'short_description': ?instance.shortDescription,
  'hours_on_date': ?instance.hoursOnDate?.toJson(),
  'access': ?instance.access?.toJson(),
  'availability': ?instance.availability,
  'checked_at': ?instance.checkedAt,
  'upcoming_events_count': ?PlaceCard._write_upcomingEventsCount(
    instance.upcomingEventsCount,
  ),
};
