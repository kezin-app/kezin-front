// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_viewer_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventViewerState _$EventViewerStateFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['is_saved', 'join_availability']);
  return EventViewerState(
    isSaved: json['is_saved'] as bool?,
    participationStatus: json['participation_status'] as String?,
    waitlistPosition: EventViewerState._read_waitlistPosition(
      json['waitlist_position'],
    ),
    joinAvailability: json['join_availability'] as String?,
    additionalProperties:
        EventViewerState._extras(json, 'additional_properties') == null
        ? const {}
        : EventViewerState._readExtras(
            EventViewerState._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventViewerStateToJson(EventViewerState instance) =>
    <String, dynamic>{
      'is_saved': ?instance.isSaved,
      'participation_status': ?instance.participationStatus,
      'waitlist_position': ?EventViewerState._write_waitlistPosition(
        instance.waitlistPosition,
      ),
      'join_availability': ?instance.joinAvailability,
    };
