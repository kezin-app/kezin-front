// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'place_event_card_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaceEventCardResponse _$PlaceEventCardResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['event_id', 'state', 'title', 'start_at'],
    disallowNullValues: const [
      'event_id',
      'state',
      'title',
      'start_at',
      'end_at',
      'category',
      'city',
      'location_label',
      'capacity',
      'joined_count',
      'seats_left',
      'is_full',
      'organizer',
      'viewer',
    ],
  );
  return PlaceEventCardResponse(
    eventId: json['event_id'] as String,
    state: json['state'] as String,
    title: json['title'] as String,
    startAt: PlaceEventCardResponse._read_startAt(json['start_at']),
    endAt: PlaceEventCardResponse._read_endAt(json['end_at']),
    cover: json['cover'] == null
        ? null
        : MediaImage.fromJson(json['cover'] as Map<String, dynamic>),
    category: json['category'] == null
        ? null
        : CatalogItem.fromJson(json['category'] as Map<String, dynamic>),
    city: json['city'] == null
        ? null
        : CatalogItem.fromJson(json['city'] as Map<String, dynamic>),
    district: json['district'] == null
        ? null
        : CatalogItem.fromJson(json['district'] as Map<String, dynamic>),
    locationLabel: json['location_label'] as String?,
    capacity: PlaceEventCardResponse._read_capacity(json['capacity']),
    joinedCount: PlaceEventCardResponse._read_joinedCount(json['joined_count']),
    seatsLeft: PlaceEventCardResponse._read_seatsLeft(json['seats_left']),
    isFull: json['is_full'] as bool?,
    restrictionLabel: json['restriction_label'] as String?,
    organizer: json['organizer'] == null
        ? null
        : EventOrganizer.fromJson(json['organizer'] as Map<String, dynamic>),
    viewer: json['viewer'] == null
        ? null
        : EventCardViewer.fromJson(json['viewer'] as Map<String, dynamic>),
    additionalProperties:
        PlaceEventCardResponse._extras(json, 'additional_properties') == null
        ? const {}
        : PlaceEventCardResponse._readExtras(
            PlaceEventCardResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$PlaceEventCardResponseToJson(
  PlaceEventCardResponse instance,
) => <String, dynamic>{
  'event_id': instance.eventId,
  'state': instance.state,
  'title': instance.title,
  'start_at': ?PlaceEventCardResponse._write_startAt(instance.startAt),
  'end_at': ?PlaceEventCardResponse._write_endAt(instance.endAt),
  'cover': ?instance.cover?.toJson(),
  'category': ?instance.category?.toJson(),
  'city': ?instance.city?.toJson(),
  'district': ?instance.district?.toJson(),
  'location_label': ?instance.locationLabel,
  'capacity': ?PlaceEventCardResponse._write_capacity(instance.capacity),
  'joined_count': ?PlaceEventCardResponse._write_joinedCount(
    instance.joinedCount,
  ),
  'seats_left': ?PlaceEventCardResponse._write_seatsLeft(instance.seatsLeft),
  'is_full': ?instance.isFull,
  'restriction_label': ?instance.restrictionLabel,
  'organizer': ?instance.organizer?.toJson(),
  'viewer': ?instance.viewer?.toJson(),
};
