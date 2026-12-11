// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'author_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthorStats _$AuthorStatsFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['events_created', 'events_attended'],
    disallowNullValues: const ['events_created', 'events_attended'],
  );
  return AuthorStats(
    eventsCreated: AuthorStats._read_eventsCreated(json['events_created']),
    eventsAttended: AuthorStats._read_eventsAttended(json['events_attended']),
    reputation: json['reputation'] == null
        ? null
        : AuthorReputation.fromJson(json['reputation'] as Map<String, dynamic>),
    additionalProperties:
        AuthorStats._extras(json, 'additional_properties') == null
        ? const {}
        : AuthorStats._readExtras(
            AuthorStats._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$AuthorStatsToJson(
  AuthorStats instance,
) => <String, dynamic>{
  'events_created': ?AuthorStats._write_eventsCreated(instance.eventsCreated),
  'events_attended': ?AuthorStats._write_eventsAttended(
    instance.eventsAttended,
  ),
  'reputation': ?instance.reputation?.toJson(),
};
