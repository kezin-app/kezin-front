// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_organizer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventOrganizer _$EventOrganizerFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'person',
      'is_commercial',
      'events_created',
      'events_attended',
      'attendance_rate_percent',
      'cancellations_90d',
      'force_majeure_cancellations_90d',
    ],
    disallowNullValues: const [
      'person',
      'is_commercial',
      'events_created',
      'events_attended',
    ],
  );
  return EventOrganizer(
    person: PersonRef.fromJson(json['person'] as Map<String, dynamic>),
    isCommercial: json['is_commercial'] as bool,
    eventsCreated: EventOrganizer._read_eventsCreated(json['events_created']),
    eventsAttended: EventOrganizer._read_eventsAttended(
      json['events_attended'],
    ),
    attendanceRatePercent: EventOrganizer._read_attendanceRatePercent(
      json['attendance_rate_percent'],
    ),
    cancellations90d: EventOrganizer._read_cancellations90d(
      json['cancellations_90d'],
    ),
    forceMajeureCancellations90d:
        EventOrganizer._read_forceMajeureCancellations90d(
          json['force_majeure_cancellations_90d'],
        ),
    additionalProperties:
        EventOrganizer._extras(json, 'additional_properties') == null
        ? const {}
        : EventOrganizer._readExtras(
            EventOrganizer._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventOrganizerToJson(EventOrganizer instance) =>
    <String, dynamic>{
      'person': instance.person.toJson(),
      'is_commercial': instance.isCommercial,
      'events_created': ?EventOrganizer._write_eventsCreated(
        instance.eventsCreated,
      ),
      'events_attended': ?EventOrganizer._write_eventsAttended(
        instance.eventsAttended,
      ),
      'attendance_rate_percent': EventOrganizer._write_attendanceRatePercent(
        instance.attendanceRatePercent,
      ),
      'cancellations_90d': EventOrganizer._write_cancellations90d(
        instance.cancellations90d,
      ),
      'force_majeure_cancellations_90d':
          EventOrganizer._write_forceMajeureCancellations90d(
            instance.forceMajeureCancellations90d,
          ),
    };
