// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'invitation_quota_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationQuotaResponse _$InvitationQuotaResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'daily_limit',
      'sent_today',
      'remaining_today',
      'resets_at',
      'cooldown',
    ],
    disallowNullValues: const [
      'daily_limit',
      'sent_today',
      'remaining_today',
      'resets_at',
    ],
  );
  return InvitationQuotaResponse(
    dailyLimit: InvitationQuotaResponse._read_dailyLimit(json['daily_limit']),
    sentToday: InvitationQuotaResponse._read_sentToday(json['sent_today']),
    remainingToday: InvitationQuotaResponse._read_remainingToday(
      json['remaining_today'],
    ),
    resetsAt: InvitationQuotaResponse._read_resetsAt(json['resets_at']),
    cooldown: json['cooldown'] == null
        ? null
        : InvitationCooldown.fromJson(json['cooldown'] as Map<String, dynamic>),
    additionalProperties:
        InvitationQuotaResponse._extras(json, 'additional_properties') == null
        ? const {}
        : InvitationQuotaResponse._readExtras(
            InvitationQuotaResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$InvitationQuotaResponseToJson(
  InvitationQuotaResponse instance,
) => <String, dynamic>{
  'daily_limit': ?InvitationQuotaResponse._write_dailyLimit(
    instance.dailyLimit,
  ),
  'sent_today': ?InvitationQuotaResponse._write_sentToday(instance.sentToday),
  'remaining_today': ?InvitationQuotaResponse._write_remainingToday(
    instance.remainingToday,
  ),
  'resets_at': ?InvitationQuotaResponse._write_resetsAt(instance.resetsAt),
  'cooldown': instance.cooldown?.toJson(),
};
