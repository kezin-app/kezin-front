// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'invitation_private_link_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationPrivateLinkCreateRequest _$InvitationPrivateLinkCreateRequestFromJson(
  Map<String, dynamic> json,
) => InvitationPrivateLinkCreateRequest(
  expiresAt: InvitationPrivateLinkCreateRequest._read_expiresAt(
    json['expires_at'],
  ),
  maxUses: InvitationPrivateLinkCreateRequest._read_maxUses(json['max_uses']),
  additionalProperties:
      InvitationPrivateLinkCreateRequest._extras(
            json,
            'additional_properties',
          ) ==
          null
      ? const {}
      : InvitationPrivateLinkCreateRequest._readExtras(
          InvitationPrivateLinkCreateRequest._extras(
            json,
            'additional_properties',
          ),
        ),
);

Map<String, dynamic> _$InvitationPrivateLinkCreateRequestToJson(
  InvitationPrivateLinkCreateRequest instance,
) => <String, dynamic>{
  'expires_at': ?InvitationPrivateLinkCreateRequest._write_expiresAt(
    instance.expiresAt,
  ),
  'max_uses': ?InvitationPrivateLinkCreateRequest._write_maxUses(
    instance.maxUses,
  ),
};
