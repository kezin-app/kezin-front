// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'invitation_cooldown.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationCooldown _$InvitationCooldownFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'cooldown_id',
      'decision_id',
      'source',
      'reason',
      'applied_at',
      'until',
      'appealable',
    ],
    disallowNullValues: const [
      'cooldown_id',
      'decision_id',
      'reason',
      'applied_at',
      'until',
      'appealable',
    ],
  );
  return InvitationCooldown(
    cooldownId: json['cooldown_id'] as String,
    decisionId: json['decision_id'] as String,
    source: InvitationCooldown._read_source(json['source']),
    reason: json['reason'] as String,
    appliedAt: InvitationCooldown._read_appliedAt(json['applied_at']),
    until: InvitationCooldown._read_until(json['until']),
    appealable: json['appealable'] as bool,
    additionalProperties:
        InvitationCooldown._extras(json, 'additional_properties') == null
        ? const {}
        : InvitationCooldown._readExtras(
            InvitationCooldown._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$InvitationCooldownToJson(InvitationCooldown instance) =>
    <String, dynamic>{
      'cooldown_id': instance.cooldownId,
      'decision_id': instance.decisionId,
      'source': InvitationCooldown._write_source(instance.source),
      'reason': instance.reason,
      'applied_at': ?InvitationCooldown._write_appliedAt(instance.appliedAt),
      'until': ?InvitationCooldown._write_until(instance.until),
      'appealable': instance.appealable,
    };
