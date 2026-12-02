// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_publish_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventPublishResponse _$EventPublishResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['event', 'outcome'],
    disallowNullValues: const [
      'event',
      'outcome',
      'join_policy_adjusted',
      'warnings',
    ],
  );
  return EventPublishResponse(
    event: PublishedEvent.fromJson(json['event'] as Map<String, dynamic>),
    outcome: json['outcome'] as String,
    joinPolicyAdjusted: json['join_policy_adjusted'] as bool?,
    warnings: (json['warnings'] as List<dynamic>?)
        ?.map((e) => EventWarning.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        EventPublishResponse._extras(json, 'additional_properties') == null
        ? const {}
        : EventPublishResponse._readExtras(
            EventPublishResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventPublishResponseToJson(
  EventPublishResponse instance,
) => <String, dynamic>{
  'event': instance.event.toJson(),
  'outcome': instance.outcome,
  'join_policy_adjusted': ?instance.joinPolicyAdjusted,
  'warnings': ?instance.warnings?.map((e) => e.toJson()).toList(),
};
