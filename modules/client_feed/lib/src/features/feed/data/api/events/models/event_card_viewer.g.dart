// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_card_viewer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventCardViewer _$EventCardViewerFromJson(Map<String, dynamic> json) =>
    EventCardViewer(
      participationStatus: json['participation_status'] as String?,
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

Map<String, dynamic> _$EventCardViewerToJson(EventCardViewer instance) =>
    <String, dynamic>{
      'participation_status': ?instance.participationStatus,
      'waitlist_position': ?EventCardViewer._write_waitlistPosition(
        instance.waitlistPosition,
      ),
    };
