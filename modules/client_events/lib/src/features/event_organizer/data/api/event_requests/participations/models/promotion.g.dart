// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'promotion.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Promotion _$PromotionFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['participation_id', 'person'],
    disallowNullValues: const ['participation_id', 'person'],
  );
  return Promotion(
    participationId: json['participation_id'] as String,
    person: PersonRef.fromJson(json['person'] as Map<String, dynamic>),
    additionalProperties:
        Promotion._extras(json, 'additional_properties') == null
        ? const {}
        : Promotion._readExtras(
            Promotion._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$PromotionToJson(Promotion instance) => <String, dynamic>{
  'participation_id': instance.participationId,
  'person': instance.person.toJson(),
};
