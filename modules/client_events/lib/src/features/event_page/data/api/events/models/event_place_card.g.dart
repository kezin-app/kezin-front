// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_place_card.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventPlaceCard _$EventPlaceCardFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['place_id', 'name'],
    disallowNullValues: const [
      'place_id',
      'name',
      'kind',
      'kind_label',
      'hours',
    ],
  );
  return EventPlaceCard(
    placeId: json['place_id'] as String,
    name: json['name'] as String,
    kind: json['kind'] as String?,
    kindLabel: json['kind_label'] as String?,
    cover: json['cover'] == null
        ? null
        : MediaImage.fromJson(json['cover'] as Map<String, dynamic>),
    hours: json['hours'] == null
        ? null
        : EventPlaceHours.fromJson(json['hours'] as Map<String, dynamic>),
    additionalProperties:
        EventPlaceCard._extras(json, 'additional_properties') == null
        ? const {}
        : EventPlaceCard._readExtras(
            EventPlaceCard._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventPlaceCardToJson(EventPlaceCard instance) =>
    <String, dynamic>{
      'place_id': instance.placeId,
      'name': instance.name,
      'kind': ?instance.kind,
      'kind_label': ?instance.kindLabel,
      'cover': ?instance.cover?.toJson(),
      'hours': ?instance.hours?.toJson(),
    };
