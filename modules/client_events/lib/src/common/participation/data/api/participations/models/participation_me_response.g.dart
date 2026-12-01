// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'participation_me_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParticipationMeResponse _$ParticipationMeResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['event_id', 'relation', 'join_mode'],
    disallowNullValues: const [
      'event_id',
      'relation',
      'join_mode',
      'leave_is_late_withdrawal',
    ],
  );
  return ParticipationMeResponse(
    eventId: json['event_id'] as String,
    relation: json['relation'] as String,
    participationId: json['participation_id'] as String?,
    status: json['status'] as String?,
    joinMode: json['join_mode'] as String,
    joinRequest: json['join_request'] == null
        ? null
        : ParticipationJoinRequestInfo.fromJson(
            json['join_request'] as Map<String, dynamic>,
          ),
    waitlist: json['waitlist'] == null
        ? null
        : ParticipationWaitlistInfo.fromJson(
            json['waitlist'] as Map<String, dynamic>,
          ),
    confirmation: json['confirmation'] == null
        ? null
        : ParticipationConfirmationInfo.fromJson(
            json['confirmation'] as Map<String, dynamic>,
          ),
    confirmationWindow: json['confirmation_window'] == null
        ? null
        : ParticipationTimeWindow.fromJson(
            json['confirmation_window'] as Map<String, dynamic>,
          ),
    leaveIsLateWithdrawal: json['leave_is_late_withdrawal'] as bool?,
    reliabilityRestriction: json['reliability_restriction'] == null
        ? null
        : ParticipationRestrictionNotice.fromJson(
            json['reliability_restriction'] as Map<String, dynamic>,
          ),
    additionalProperties:
        ParticipationMeResponse._extras(json, 'additional_properties') == null
        ? const {}
        : ParticipationMeResponse._readExtras(
            ParticipationMeResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$ParticipationMeResponseToJson(
  ParticipationMeResponse instance,
) => <String, dynamic>{
  'event_id': instance.eventId,
  'relation': instance.relation,
  'participation_id': ?instance.participationId,
  'status': ?instance.status,
  'join_mode': instance.joinMode,
  'join_request': ?instance.joinRequest?.toJson(),
  'waitlist': ?instance.waitlist?.toJson(),
  'confirmation': ?instance.confirmation?.toJson(),
  'confirmation_window': ?instance.confirmationWindow?.toJson(),
  'leave_is_late_withdrawal': ?instance.leaveIsLateWithdrawal,
  'reliability_restriction': ?instance.reliabilityRestriction?.toJson(),
};
