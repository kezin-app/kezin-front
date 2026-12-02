// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'invitation_send_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationSendRequest _$InvitationSendRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['event_id', 'recipient_user_ids'],
    disallowNullValues: const ['event_id', 'recipient_user_ids'],
  );
  return InvitationSendRequest(
    eventId: json['event_id'] as String,
    recipientUserIds: (json['recipient_user_ids'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    additionalProperties:
        InvitationSendRequest._extras(json, 'additional_properties') == null
        ? const {}
        : InvitationSendRequest._readExtras(
            InvitationSendRequest._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$InvitationSendRequestToJson(
  InvitationSendRequest instance,
) => <String, dynamic>{
  'event_id': instance.eventId,
  'recipient_user_ids': instance.recipientUserIds,
};
