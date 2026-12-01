// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_cost_outside.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventCostOutside _$EventCostOutsideFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['amount_kzt', 'covers'],
    disallowNullValues: const ['amount_kzt', 'covers'],
  );
  return EventCostOutside(
    amountKzt: EventCostOutside._read_amountKzt(json['amount_kzt']),
    covers: json['covers'] as String,
    howPaid: json['how_paid'] as String?,
    additionalProperties:
        EventCostOutside._extras(json, 'additional_properties') == null
        ? const {}
        : EventCostOutside._readExtras(
            EventCostOutside._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventCostOutsideToJson(EventCostOutside instance) =>
    <String, dynamic>{
      'amount_kzt': ?EventCostOutside._write_amountKzt(instance.amountKzt),
      'covers': instance.covers,
      'how_paid': ?instance.howPaid,
    };
