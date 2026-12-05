// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_card_viewer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventCardViewer _$EventCardViewerFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'is_saved',
      'participation_status',
      'waitlist_position',
    ],
    disallowNullValues: const ['is_saved'],
  );
  return EventCardViewer(
    isSaved: json['is_saved'] as bool,
    participationStatus: EventCardViewer._read_participationStatus(
      json['participation_status'],
    ),
    waitlistPosition: EventCardViewer._read_waitlistPosition(
      json['waitlist_position'],
    ),
    additionalProperties:
        EventCardViewer._extras(json, 'additional_properties') == null
        ? const {}
        : EventCardViewer._readExtras(
            EventCardViewer._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventCardViewerToJson(EventCardViewer instance) =>
    <String, dynamic>{
      'is_saved': instance.isSaved,
      'participation_status': EventCardViewer._write_participationStatus(
        instance.participationStatus,
      ),
      'waitlist_position': EventCardViewer._write_waitlistPosition(
        instance.waitlistPosition,
      ),
    };
