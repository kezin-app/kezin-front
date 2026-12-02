// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'invitation_share_payload_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationSharePayloadResponse _$InvitationSharePayloadResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'event_id',
      'link_kind',
      'has_link',
      'url',
      'subject',
      'text',
      'can_manage_link',
    ],
    disallowNullValues: const [
      'event_id',
      'has_link',
      'subject',
      'text',
      'can_manage_link',
    ],
  );
  return InvitationSharePayloadResponse(
    eventId: json['event_id'] as String,
    linkKind: InvitationSharePayloadResponse._read_linkKind(json['link_kind']),
    hasLink: json['has_link'] as bool,
    url: json['url'] as String?,
    subject: json['subject'] as String,
    text: json['text'] as String,
    canManageLink: json['can_manage_link'] as bool,
    additionalProperties:
        InvitationSharePayloadResponse._extras(json, 'additional_properties') ==
            null
        ? const {}
        : InvitationSharePayloadResponse._readExtras(
            InvitationSharePayloadResponse._extras(
              json,
              'additional_properties',
            ),
          ),
  );
}

Map<String, dynamic> _$InvitationSharePayloadResponseToJson(
  InvitationSharePayloadResponse instance,
) => <String, dynamic>{
  'event_id': instance.eventId,
  'link_kind': InvitationSharePayloadResponse._write_linkKind(
    instance.linkKind,
  ),
  'has_link': instance.hasLink,
  'url': instance.url,
  'subject': instance.subject,
  'text': instance.text,
  'can_manage_link': instance.canManageLink,
};
