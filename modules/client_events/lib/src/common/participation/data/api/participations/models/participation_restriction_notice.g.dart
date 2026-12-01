// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'participation_restriction_notice.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParticipationRestrictionNotice _$ParticipationRestrictionNoticeFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'restriction_id',
      'decision_id',
      'reason',
      'appealable',
    ],
    disallowNullValues: const [
      'restriction_id',
      'decision_id',
      'reason',
      'applied_at',
      'appealable',
    ],
  );
  return ParticipationRestrictionNotice(
    restrictionId: json['restriction_id'] as String,
    decisionId: json['decision_id'] as String,
    reason: json['reason'] as String,
    appliedAt: ParticipationRestrictionNotice._read_appliedAt(
      json['applied_at'],
    ),
    endsAt: ParticipationRestrictionNotice._read_endsAt(json['ends_at']),
    appealable: json['appealable'] as bool,
    additionalProperties:
        ParticipationRestrictionNotice._extras(json, 'additional_properties') ==
            null
        ? const {}
        : ParticipationRestrictionNotice._readExtras(
            ParticipationRestrictionNotice._extras(
              json,
              'additional_properties',
            ),
          ),
  );
}

Map<String, dynamic> _$ParticipationRestrictionNoticeToJson(
  ParticipationRestrictionNotice instance,
) => <String, dynamic>{
  'restriction_id': instance.restrictionId,
  'decision_id': instance.decisionId,
  'reason': instance.reason,
  'applied_at': ?ParticipationRestrictionNotice._write_appliedAt(
    instance.appliedAt,
  ),
  'ends_at': ?ParticipationRestrictionNotice._write_endsAt(instance.endsAt),
  'appealable': instance.appealable,
};
