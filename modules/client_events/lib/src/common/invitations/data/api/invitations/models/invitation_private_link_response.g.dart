// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'invitation_private_link_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationPrivateLinkResponse _$InvitationPrivateLinkResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'private_link_id',
      'url',
      'status',
      'expires_at',
      'max_uses',
      'uses_count',
      'valid_until',
      'created_at',
    ],
    disallowNullValues: const [
      'private_link_id',
      'url',
      'uses_count',
      'valid_until',
      'created_at',
    ],
  );
  return InvitationPrivateLinkResponse(
    privateLinkId: json['private_link_id'] as String,
    url: json['url'] as String,
    status: InvitationPrivateLinkResponse._read_status(json['status']),
    expiresAt: InvitationPrivateLinkResponse._read_expiresAt(
      json['expires_at'],
    ),
    maxUses: InvitationPrivateLinkResponse._read_maxUses(json['max_uses']),
    usesCount: InvitationPrivateLinkResponse._read_usesCount(
      json['uses_count'],
    ),
    validUntil: InvitationPrivateLinkResponse._read_validUntil(
      json['valid_until'],
    ),
    createdAt: InvitationPrivateLinkResponse._read_createdAt(
      json['created_at'],
    ),
    additionalProperties:
        InvitationPrivateLinkResponse._extras(json, 'additional_properties') ==
            null
        ? const {}
        : InvitationPrivateLinkResponse._readExtras(
            InvitationPrivateLinkResponse._extras(
              json,
              'additional_properties',
            ),
          ),
  );
}

Map<String, dynamic> _$InvitationPrivateLinkResponseToJson(
  InvitationPrivateLinkResponse instance,
) => <String, dynamic>{
  'private_link_id': instance.privateLinkId,
  'url': instance.url,
  'status': InvitationPrivateLinkResponse._write_status(instance.status),
  'expires_at': InvitationPrivateLinkResponse._write_expiresAt(
    instance.expiresAt,
  ),
  'max_uses': InvitationPrivateLinkResponse._write_maxUses(instance.maxUses),
  'uses_count': ?InvitationPrivateLinkResponse._write_usesCount(
    instance.usesCount,
  ),
  'valid_until': ?InvitationPrivateLinkResponse._write_validUntil(
    instance.validUntil,
  ),
  'created_at': ?InvitationPrivateLinkResponse._write_createdAt(
    instance.createdAt,
  ),
};
