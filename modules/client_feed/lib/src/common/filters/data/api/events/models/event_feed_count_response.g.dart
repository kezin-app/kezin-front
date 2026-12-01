// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_feed_count_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventFeedCountResponse _$EventFeedCountResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['count'],
    disallowNullValues: const ['count'],
  );
  return EventFeedCountResponse(
    count: EventFeedCountResponse._read_count(json['count']),
    additionalProperties:
        EventFeedCountResponse._extras(json, 'additional_properties') == null
        ? const {}
        : EventFeedCountResponse._readExtras(
            EventFeedCountResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventFeedCountResponseToJson(
  EventFeedCountResponse instance,
) => <String, dynamic>{
  'count': ?EventFeedCountResponse._write_count(instance.count),
};
