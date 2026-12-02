// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_viewer_card.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventViewerCard _$EventViewerCardFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'event_id',
      'type',
      'state',
      'title',
      'start_at',
      'end_at',
      'time_group',
      'cover',
      'category',
      'city',
      'district',
      'location_label',
      'capacity',
      'joined_count',
      'seats_left',
      'is_full',
      'restriction_label',
      'organizer',
      'viewer',
    ],
    disallowNullValues: const [
      'event_id',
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
  return EventViewerCard(
    eventId: json['event_id'] as String,
    type: EventViewerCard._read_type(json['type']),
    state: EventViewerCard._read_state(json['state']),
    title: json['title'] as String,
    startAt: EventViewerCard._read_startAt(json['start_at']),
    endAt: EventViewerCard._read_endAt(json['end_at']),
    timeGroup: EventViewerCard._read_timeGroup(json['time_group']),
    cover: json['cover'] == null
        ? null
        : MediaImage.fromJson(json['cover'] as Map<String, dynamic>),
    category: CatalogItem.fromJson(json['category'] as Map<String, dynamic>),
    city: CatalogItem.fromJson(json['city'] as Map<String, dynamic>),
    district: json['district'] == null
        ? null
        : CatalogItem.fromJson(json['district'] as Map<String, dynamic>),
    locationLabel: json['location_label'] as String,
    capacity: EventViewerCard._read_capacity(json['capacity']),
    joinedCount: EventViewerCard._read_joinedCount(json['joined_count']),
    seatsLeft: EventViewerCard._read_seatsLeft(json['seats_left']),
    isFull: json['is_full'] as bool,
    restrictionLabel: json['restriction_label'] as String?,
    organizer: EventOrganizer.fromJson(
      json['organizer'] as Map<String, dynamic>,
    ),
    viewer: EventCardViewer.fromJson(json['viewer'] as Map<String, dynamic>),
    additionalProperties:
        EventViewerCard._extras(json, 'additional_properties') == null
        ? const {}
        : EventViewerCard._readExtras(
            EventViewerCard._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventViewerCardToJson(EventViewerCard instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'type': EventViewerCard._write_type(instance.type),
      'state': EventViewerCard._write_state(instance.state),
      'title': instance.title,
      'start_at': ?EventViewerCard._write_startAt(instance.startAt),
      'end_at': ?EventViewerCard._write_endAt(instance.endAt),
      'time_group': EventViewerCard._write_timeGroup(instance.timeGroup),
      'cover': instance.cover?.toJson(),
      'category': instance.category.toJson(),
      'city': instance.city.toJson(),
      'district': instance.district?.toJson(),
      'location_label': instance.locationLabel,
      'capacity': ?EventViewerCard._write_capacity(instance.capacity),
      'joined_count': ?EventViewerCard._write_joinedCount(instance.joinedCount),
      'seats_left': ?EventViewerCard._write_seatsLeft(instance.seatsLeft),
      'is_full': instance.isFull,
      'restriction_label': instance.restrictionLabel,
      'organizer': instance.organizer.toJson(),
      'viewer': instance.viewer.toJson(),
    };
