// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'invitation_private_link_redeem_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationPrivateLinkRedeemRequest _$InvitationPrivateLinkRedeemRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['token'],
    disallowNullValues: const ['token'],
  );
  return InvitationPrivateLinkRedeemRequest(
    token: json['token'] as String,
    additionalProperties:
        InvitationPrivateLinkRedeemRequest._extras(
              json,
              'additional_properties',
            ) ==
            null
        ? const {}
        : InvitationPrivateLinkRedeemRequest._readExtras(
            InvitationPrivateLinkRedeemRequest._extras(
              json,
              'additional_properties',
            ),
          ),
  );
}

Map<String, dynamic> _$InvitationPrivateLinkRedeemRequestToJson(
  InvitationPrivateLinkRedeemRequest instance,
) => <String, dynamic>{'token': instance.token};
