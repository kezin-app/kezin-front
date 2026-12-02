// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_location_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventLocationInput _$EventLocationInputFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['place_id', 'address']);
  return EventLocationInput(
    placeId: json['place_id'] as String?,
    address: json['address'] == null
        ? null
        : Address.fromJson(json['address'] as Map<String, dynamic>),
    additionalProperties:
        EventLocationInput._extras(json, 'additional_properties') == null
        ? const {}
        : EventLocationInput._readExtras(
            EventLocationInput._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventLocationInputToJson(EventLocationInput instance) =>
    <String, dynamic>{
      'place_id': instance.placeId,
      'address': instance.address?.toJson(),
    };
