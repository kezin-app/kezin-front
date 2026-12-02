// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'request_decision.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestDecision _$RequestDecisionFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['participation_id', 'outcome'],
    disallowNullValues: const ['participation_id', 'outcome'],
  );
  return RequestDecision(
    participationId: json['participation_id'] as String,
    outcome: json['outcome'] as String,
    waitlistPosition: RequestDecision._read_waitlistPosition(
      json['waitlist_position'],
    ),
    additionalProperties:
        RequestDecision._extras(json, 'additional_properties') == null
        ? const {}
        : RequestDecision._readExtras(
            RequestDecision._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$RequestDecisionToJson(RequestDecision instance) =>
    <String, dynamic>{
      'participation_id': instance.participationId,
      'outcome': instance.outcome,
      'waitlist_position': ?RequestDecision._write_waitlistPosition(
        instance.waitlistPosition,
      ),
    };
