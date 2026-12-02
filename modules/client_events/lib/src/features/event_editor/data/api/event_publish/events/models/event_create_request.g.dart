// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventCreateRequest _$EventCreateRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'client_draft_id',
      'type',
      'title',
      'description',
      'category_id',
      'languages',
      'start_at',
      'end_at',
      'city_id',
      'location',
      'capacity',
      'join_policy',
    ],
    disallowNullValues: const [
      'client_draft_id',
      'type',
      'title',
      'description',
      'category_id',
      'languages',
      'start_at',
      'end_at',
      'city_id',
      'location',
      'capacity',
      'join_policy',
      'photos',
    ],
  );
  return EventCreateRequest(
    clientDraftId: json['client_draft_id'] as String,
    type: json['type'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    categoryId: json['category_id'] as String,
    languages: (json['languages'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    startAt: json['start_at'] as String,
    endAt: json['end_at'] as String,
    cityId: json['city_id'] as String,
    location: EventLocationInput.fromJson(
      json['location'] as Map<String, dynamic>,
    ),
    meetingPoint: json['meeting_point'] == null
        ? null
        : EventMeetingPointInput.fromJson(
            json['meeting_point'] as Map<String, dynamic>,
          ),
    capacity: EventCreateRequest._read_capacity(json['capacity']),
    joinPolicy: json['join_policy'] as String,
    restriction: json['restriction'] == null
        ? null
        : EventRestrictionInput.fromJson(
            json['restriction'] as Map<String, dynamic>,
          ),
    attributes: json['attributes'] == null
        ? null
        : EventAttributesInput.fromJson(
            json['attributes'] as Map<String, dynamic>,
          ),
    photos: (json['photos'] as List<dynamic>?)
        ?.map((e) => EventPhotoInput.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        EventCreateRequest._extras(json, 'additional_properties') == null
        ? const {}
        : EventCreateRequest._readExtras(
            EventCreateRequest._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventCreateRequestToJson(EventCreateRequest instance) =>
    <String, dynamic>{
      'client_draft_id': instance.clientDraftId,
      'type': instance.type,
      'title': instance.title,
      'description': instance.description,
      'category_id': instance.categoryId,
      'languages': instance.languages,
      'start_at': instance.startAt,
      'end_at': instance.endAt,
      'city_id': instance.cityId,
      'location': instance.location.toJson(),
      'meeting_point': ?instance.meetingPoint?.toJson(),
      'capacity': ?EventCreateRequest._write_capacity(instance.capacity),
      'join_policy': instance.joinPolicy,
      'restriction': ?instance.restriction?.toJson(),
      'attributes': ?instance.attributes?.toJson(),
      'photos': ?instance.photos?.map((e) => e.toJson()).toList(),
    };
