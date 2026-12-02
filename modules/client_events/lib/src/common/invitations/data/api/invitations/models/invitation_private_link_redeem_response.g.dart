// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'invitation_private_link_redeem_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationPrivateLinkAccepted _$InvitationPrivateLinkAcceptedFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['event', 'already_member'],
    disallowNullValues: const ['event', 'already_member'],
  );
  return InvitationPrivateLinkAccepted(
    event: EventRef.fromJson(json['event'] as Map<String, dynamic>),
    alreadyMember: json['already_member'] as bool,
    additionalProperties:
        InvitationPrivateLinkAccepted._extras(json, 'additional_properties') ==
            null
        ? const {}
        : InvitationPrivateLinkAccepted._readExtras(
            InvitationPrivateLinkAccepted._extras(
              json,
              'additional_properties',
            ),
          ),
  );
}

Map<String, dynamic> _$InvitationPrivateLinkAcceptedToJson(
  InvitationPrivateLinkAccepted instance,
) => <String, dynamic>{
  'event': instance.event.toJson(),
  'already_member': instance.alreadyMember,
};

InvitationPrivateLinkActivePreview _$InvitationPrivateLinkActivePreviewFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'title',
      'start_date',
      'start_at',
      'organizer_display_name',
      'is_private',
    ],
    disallowNullValues: const [
      'title',
      'start_date',
      'start_at',
      'organizer_display_name',
      'is_private',
    ],
  );
  return InvitationPrivateLinkActivePreview(
    title: json['title'] as String,
    startDate: json['start_date'] as String,
    startAt: InvitationPrivateLinkActivePreview._read_startAt(json['start_at']),
    organizerDisplayName: json['organizer_display_name'] as String,
    isPrivate: InvitationPrivateLinkActivePreview._read_isPrivate(
      json['is_private'],
    ),
    additionalProperties:
        InvitationPrivateLinkActivePreview._extras(
              json,
              'additional_properties',
            ) ==
            null
        ? const {}
        : InvitationPrivateLinkActivePreview._readExtras(
            InvitationPrivateLinkActivePreview._extras(
              json,
              'additional_properties',
            ),
          ),
  );
}

Map<String, dynamic> _$InvitationPrivateLinkActivePreviewToJson(
  InvitationPrivateLinkActivePreview instance,
) => <String, dynamic>{
  'title': instance.title,
  'start_date': instance.startDate,
  'start_at': ?InvitationPrivateLinkActivePreview._write_startAt(
    instance.startAt,
  ),
  'organizer_display_name': instance.organizerDisplayName,
  'is_private': ?InvitationPrivateLinkActivePreview._write_isPrivate(
    instance.isPrivate,
  ),
};

InvitationPrivateLinkCancelledPreview
_$InvitationPrivateLinkCancelledPreviewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['title', 'is_private'],
    disallowNullValues: const ['title', 'is_private'],
  );
  return InvitationPrivateLinkCancelledPreview(
    title: json['title'] as String,
    isPrivate: InvitationPrivateLinkCancelledPreview._read_isPrivate(
      json['is_private'],
    ),
    additionalProperties:
        InvitationPrivateLinkCancelledPreview._extras(
              json,
              'additional_properties',
            ) ==
            null
        ? const {}
        : InvitationPrivateLinkCancelledPreview._readExtras(
            InvitationPrivateLinkCancelledPreview._extras(
              json,
              'additional_properties',
            ),
          ),
  );
}

Map<String, dynamic> _$InvitationPrivateLinkCancelledPreviewToJson(
  InvitationPrivateLinkCancelledPreview instance,
) => <String, dynamic>{
  'title': instance.title,
  'is_private': ?InvitationPrivateLinkCancelledPreview._write_isPrivate(
    instance.isPrivate,
  ),
};
