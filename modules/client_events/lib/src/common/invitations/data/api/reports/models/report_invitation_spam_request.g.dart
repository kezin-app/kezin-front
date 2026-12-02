// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_invitation_spam_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportInvitationSpamRequest _$ReportInvitationSpamRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['invitation_id'],
    disallowNullValues: const ['invitation_id'],
  );
  return ReportInvitationSpamRequest(
    invitationId: json['invitation_id'] as String,
    additionalProperties:
        ReportInvitationSpamRequest._extras(json, 'additional_properties') ==
            null
        ? const {}
        : ReportInvitationSpamRequest._readExtras(
            ReportInvitationSpamRequest._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$ReportInvitationSpamRequestToJson(
  ReportInvitationSpamRequest instance,
) => <String, dynamic>{'invitation_id': instance.invitationId};
