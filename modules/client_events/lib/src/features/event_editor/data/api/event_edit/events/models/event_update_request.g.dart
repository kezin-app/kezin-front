// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventUpdateRequest _$EventUpdateRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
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
  return EventUpdateRequest(
    categoryId: json['category_id'] as String?,
    languages: (json['languages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    startAt: json['start_at'] as String?,
    endAt: json['end_at'] as String?,
    cityId: json['city_id'] as String?,
    location: json['location'] == null
        ? null
        : EventLocationInput.fromJson(json['location'] as Map<String, dynamic>),
    capacity: EventUpdateRequest._read_capacity(json['capacity']),
    joinPolicy: json['join_policy'] as String?,
    photos: (json['photos'] as List<dynamic>?)
        ?.map((e) => PhotoInput.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        EventUpdateRequest._extras(json, 'additional_properties') == null
        ? const {}
        : EventUpdateRequest._readExtras(
            EventUpdateRequest._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventUpdateRequestToJson(EventUpdateRequest instance) =>
    <String, dynamic>{
      'category_id': ?instance.categoryId,
      'languages': ?instance.languages,
      'start_at': ?instance.startAt,
      'end_at': ?instance.endAt,
      'city_id': ?instance.cityId,
      'location': ?instance.location?.toJson(),
      'capacity': ?EventUpdateRequest._write_capacity(instance.capacity),
      'join_policy': ?instance.joinPolicy,
      'photos': ?instance.photos?.map((e) => e.toJson()).toList(),
    };
