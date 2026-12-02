// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_detail_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventDetailResponse _$EventDetailResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['event_id', 'audience', 'state', 'title'],
    disallowNullValues: const [
      'event_id',
      'audience',
      'type',
      'state',
      'title',
      'description',
      'category',
      'languages',
      'start_at',
      'end_at',
      'location',
      'capacity',
      'joined_count',
      'seats_left',
      'is_full',
      'join_policy',
      'attributes',
      'photos',
      'organizer',
      'available_actions',
    ],
  );
  return EventDetailResponse(
    eventId: json['event_id'] as String,
    audience: json['audience'] as String,
    type: json['type'] as String?,
    state: json['state'] as String,
    title: json['title'] as String,
    description: json['description'] as String?,
    category: json['category'] == null
        ? null
        : CatalogItem.fromJson(json['category'] as Map<String, dynamic>),
    languages: (json['languages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    startAt: EventDetailResponse._read_startAt(json['start_at']),
    endAt: EventDetailResponse._read_endAt(json['end_at']),
    location: json['location'] == null
        ? null
        : EventLocation.fromJson(json['location'] as Map<String, dynamic>),
    meetingPoint: json['meeting_point'] == null
        ? null
        : EventMeetingPoint.fromJson(
            json['meeting_point'] as Map<String, dynamic>,
          ),
    capacity: EventDetailResponse._read_capacity(json['capacity']),
    joinedCount: EventDetailResponse._read_joinedCount(json['joined_count']),
    seatsLeft: EventDetailResponse._read_seatsLeft(json['seats_left']),
    isFull: json['is_full'] as bool?,
    joinPolicy: json['join_policy'] as String?,
    restriction: json['restriction'] == null
        ? null
        : EventRestriction.fromJson(
            json['restriction'] as Map<String, dynamic>,
          ),
    attributes: json['attributes'] == null
        ? null
        : EventAttributes.fromJson(json['attributes'] as Map<String, dynamic>),
    photos: (json['photos'] as List<dynamic>?)
        ?.map((e) => MediaImage.fromJson(e as Map<String, dynamic>))
        .toList(),
    organizer: json['organizer'] == null
        ? null
        : EventOrganizer.fromJson(json['organizer'] as Map<String, dynamic>),
    availableActions: (json['available_actions'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    returnReason: json['return_reason'] as String?,
    cancellation: json['cancellation'] == null
        ? null
        : EventCancellation.fromJson(
            json['cancellation'] as Map<String, dynamic>,
          ),
    viewer: json['viewer'] == null
        ? null
        : EventViewerState.fromJson(json['viewer'] as Map<String, dynamic>),
    additionalProperties:
        EventDetailResponse._extras(json, 'additional_properties') == null
        ? const {}
        : EventDetailResponse._readExtras(
            EventDetailResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventDetailResponseToJson(
  EventDetailResponse instance,
) => <String, dynamic>{
  'event_id': instance.eventId,
  'audience': instance.audience,
  'type': ?instance.type,
  'state': instance.state,
  'title': instance.title,
  'description': ?instance.description,
  'category': ?instance.category?.toJson(),
  'languages': ?instance.languages,
  'start_at': ?EventDetailResponse._write_startAt(instance.startAt),
  'end_at': ?EventDetailResponse._write_endAt(instance.endAt),
  'location': ?instance.location?.toJson(),
  'meeting_point': ?instance.meetingPoint?.toJson(),
  'capacity': ?EventDetailResponse._write_capacity(instance.capacity),
  'joined_count': ?EventDetailResponse._write_joinedCount(instance.joinedCount),
  'seats_left': ?EventDetailResponse._write_seatsLeft(instance.seatsLeft),
  'is_full': ?instance.isFull,
  'join_policy': ?instance.joinPolicy,
  'restriction': ?instance.restriction?.toJson(),
  'attributes': ?instance.attributes?.toJson(),
  'photos': ?instance.photos?.map((e) => e.toJson()).toList(),
  'organizer': ?instance.organizer?.toJson(),
  'available_actions': ?instance.availableActions,
  'return_reason': ?instance.returnReason,
  'cancellation': ?instance.cancellation?.toJson(),
  'viewer': ?instance.viewer?.toJson(),
};
