// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_card.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventCard _$EventCardFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'event_id',
      'state',
      'title',
      'start_at',
      'time_group',
    ],
    disallowNullValues: const [
      'event_id',
      'state',
      'title',
      'start_at',
      'end_at',
      'time_group',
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
  return EventCard(
    eventId: json['event_id'] as String,
    state: json['state'] as String,
    title: json['title'] as String,
    startAt: EventCard._read_startAt(json['start_at']),
    endAt: EventCard._read_endAt(json['end_at']),
    timeGroup: json['time_group'] as String,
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
    capacity: EventCard._read_capacity(json['capacity']),
    joinedCount: EventCard._read_joinedCount(json['joined_count']),
    seatsLeft: EventCard._read_seatsLeft(json['seats_left']),
    isFull: json['is_full'] as bool?,
    restrictionLabel: json['restriction_label'] as String?,
    organizer: json['organizer'] == null
        ? null
        : EventOrganizer.fromJson(json['organizer'] as Map<String, dynamic>),
    viewer: json['viewer'] == null
        ? null
        : EventCardViewer.fromJson(json['viewer'] as Map<String, dynamic>),
    additionalProperties:
        EventCard._extras(json, 'additional_properties') == null
        ? const {}
        : EventCard._readExtras(
            EventCard._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventCardToJson(EventCard instance) => <String, dynamic>{
  'event_id': instance.eventId,
  'state': instance.state,
  'title': instance.title,
  'start_at': ?EventCard._write_startAt(instance.startAt),
  'end_at': ?EventCard._write_endAt(instance.endAt),
  'time_group': instance.timeGroup,
  'cover': ?instance.cover?.toJson(),
  'category': ?instance.category?.toJson(),
  'city': ?instance.city?.toJson(),
  'district': ?instance.district?.toJson(),
  'location_label': ?instance.locationLabel,
  'capacity': ?EventCard._write_capacity(instance.capacity),
  'joined_count': ?EventCard._write_joinedCount(instance.joinedCount),
  'seats_left': ?EventCard._write_seatsLeft(instance.seatsLeft),
  'is_full': ?instance.isFull,
  'restriction_label': ?instance.restrictionLabel,
  'organizer': ?instance.organizer?.toJson(),
  'viewer': ?instance.viewer?.toJson(),
};
