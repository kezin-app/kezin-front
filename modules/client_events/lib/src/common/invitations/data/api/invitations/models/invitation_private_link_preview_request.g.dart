// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'invitation_private_link_preview_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationPrivateLinkPreviewRequest
_$InvitationPrivateLinkPreviewRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['token'],
    disallowNullValues: const ['token'],
  );
  return InvitationPrivateLinkPreviewRequest(
    token: json['token'] as String,
    additionalProperties:
        InvitationPrivateLinkPreviewRequest._extras(
              json,
              'additional_properties',
            ) ==
            null
        ? const {}
        : InvitationPrivateLinkPreviewRequest._readExtras(
            InvitationPrivateLinkPreviewRequest._extras(
              json,
              'additional_properties',
            ),
          ),
  );
}

Map<String, dynamic> _$InvitationPrivateLinkPreviewRequestToJson(
  InvitationPrivateLinkPreviewRequest instance,
) => <String, dynamic>{'token': instance.token};
