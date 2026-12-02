// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'invitation_send_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationSendResponse _$InvitationSendResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['remaining_today', 'resets_at'],
    disallowNullValues: const ['remaining_today', 'resets_at'],
  );
  return InvitationSendResponse(
    remainingToday: InvitationSendResponse._read_remainingToday(
      json['remaining_today'],
    ),
    resetsAt: InvitationSendResponse._read_resetsAt(json['resets_at']),
    additionalProperties:
        InvitationSendResponse._extras(json, 'additional_properties') == null
        ? const {}
        : InvitationSendResponse._readExtras(
            InvitationSendResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$InvitationSendResponseToJson(
  InvitationSendResponse instance,
) => <String, dynamic>{
  'remaining_today': ?InvitationSendResponse._write_remainingToday(
    instance.remainingToday,
  ),
  'resets_at': ?InvitationSendResponse._write_resetsAt(instance.resetsAt),
};
