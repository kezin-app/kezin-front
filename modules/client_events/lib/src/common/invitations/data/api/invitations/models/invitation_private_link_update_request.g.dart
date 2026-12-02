// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'invitation_private_link_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationPrivateLinkUpdateRequest _$InvitationPrivateLinkUpdateRequestFromJson(
  Map<String, dynamic> json,
) => InvitationPrivateLinkUpdateRequest(
  expiresAt: InvitationPrivateLinkUpdateRequest._read_expiresAt(
    json['expires_at'],
  ),
  maxUses: InvitationPrivateLinkUpdateRequest._read_maxUses(json['max_uses']),
  additionalProperties:
      InvitationPrivateLinkUpdateRequest._extras(
            json,
            'additional_properties',
          ) ==
          null
      ? const {}
      : InvitationPrivateLinkUpdateRequest._readExtras(
          InvitationPrivateLinkUpdateRequest._extras(
            json,
            'additional_properties',
          ),
        ),
);

Map<String, dynamic> _$InvitationPrivateLinkUpdateRequestToJson(
  InvitationPrivateLinkUpdateRequest instance,
) => <String, dynamic>{
  'expires_at': ?InvitationPrivateLinkUpdateRequest._write_expiresAt(
    instance.expiresAt,
  ),
  'max_uses': ?InvitationPrivateLinkUpdateRequest._write_maxUses(
    instance.maxUses,
  ),
};
