// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_edit_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventEditView _$EventEditViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['event_id', 'state'],
    disallowNullValues: const [
      'event_id',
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
      'join_policy',
      'attributes',
      'photos',
    ],
  );
  return EventEditView(
    eventId: json['event_id'] as String,
    type: json['type'] as String?,
    state: json['state'] as String,
    title: json['title'] as String?,
    description: json['description'] as String?,
    category: json['category'] == null
        ? null
        : CatalogItem.fromJson(json['category'] as Map<String, dynamic>),
    languages: (json['languages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    startAt: json['start_at'] as String?,
    endAt: json['end_at'] as String?,
    location: json['location'] == null
        ? null
        : EventLocation.fromJson(json['location'] as Map<String, dynamic>),
    meetingPoint: json['meeting_point'] == null
        ? null
        : MeetingPoint.fromJson(json['meeting_point'] as Map<String, dynamic>),
    capacity: EventEditView._read_capacity(json['capacity']),
    joinedCount: EventEditView._read_joinedCount(json['joined_count']),
    joinPolicy: json['join_policy'] as String?,
    restriction: json['restriction'] == null
        ? null
        : Restriction.fromJson(json['restriction'] as Map<String, dynamic>),
    attributes: json['attributes'] == null
        ? null
        : Attributes.fromJson(json['attributes'] as Map<String, dynamic>),
    photos: (json['photos'] as List<dynamic>?)
        ?.map((e) => Photo.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        EventEditView._extras(json, 'additional_properties') == null
        ? const {}
        : EventEditView._readExtras(
            EventEditView._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventEditViewToJson(EventEditView instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'type': ?instance.type,
      'state': instance.state,
      'title': ?instance.title,
      'description': ?instance.description,
      'category': ?instance.category?.toJson(),
      'languages': ?instance.languages,
      'start_at': ?instance.startAt,
      'end_at': ?instance.endAt,
      'location': ?instance.location?.toJson(),
      'meeting_point': ?instance.meetingPoint?.toJson(),
      'capacity': ?EventEditView._write_capacity(instance.capacity),
      'joined_count': ?EventEditView._write_joinedCount(instance.joinedCount),
      'join_policy': ?instance.joinPolicy,
      'restriction': ?instance.restriction?.toJson(),
      'attributes': ?instance.attributes?.toJson(),
      'photos': ?instance.photos?.map((e) => e.toJson()).toList(),
    };
