// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'plan_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlanItem _$PlanItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'event',
      'cover',
      'place_name',
      'role',
      'participation_status',
      'waitlist_position',
      'organizer_check_off',
      'next_action',
      'cancellation_reason',
      'chat',
    ],
    disallowNullValues: const ['event'],
  );
  return PlanItem(
    event: EventRef.fromJson(json['event'] as Map<String, dynamic>),
    cover: json['cover'] == null
        ? null
        : MediaImage.fromJson(json['cover'] as Map<String, dynamic>),
    placeName: json['place_name'] as String?,
    role: PlanItem._read_role(json['role']),
    participationStatus: PlanItem._read_participationStatus(
      json['participation_status'],
    ),
    waitlistPosition: PlanItem._read_waitlistPosition(
      json['waitlist_position'],
    ),
    organizerCheckOff: PlanItem._read_organizerCheckOff(
      json['organizer_check_off'],
    ),
    nextAction: PlanItem._read_nextAction(json['next_action']),
    cancellationReason: json['cancellation_reason'] as String?,
    chat: json['chat'] == null
        ? null
        : PlanChatEntry.fromJson(json['chat'] as Map<String, dynamic>),
    additionalProperties:
        PlanItem._extras(json, 'additional_properties') == null
        ? const {}
        : PlanItem._readExtras(PlanItem._extras(json, 'additional_properties')),
  );
}

Map<String, dynamic> _$PlanItemToJson(PlanItem instance) => <String, dynamic>{
  'event': instance.event.toJson(),
  'cover': instance.cover?.toJson(),
  'place_name': instance.placeName,
  'role': PlanItem._write_role(instance.role),
  'participation_status': PlanItem._write_participationStatus(
    instance.participationStatus,
  ),
  'waitlist_position': PlanItem._write_waitlistPosition(
    instance.waitlistPosition,
  ),
  'organizer_check_off': PlanItem._write_organizerCheckOff(
    instance.organizerCheckOff,
  ),
  'next_action': PlanItem._write_nextAction(instance.nextAction),
  'cancellation_reason': instance.cancellationReason,
  'chat': instance.chat?.toJson(),
};
