// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_cost_outside_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventCostOutsideInput _$EventCostOutsideInputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['amount_kzt', 'covers', 'how_paid'],
    disallowNullValues: const ['amount_kzt', 'covers'],
  );
  return EventCostOutsideInput(
    amountKzt: EventCostOutsideInput._read_amountKzt(json['amount_kzt']),
    covers: json['covers'] as String,
    howPaid: json['how_paid'] as String?,
    additionalProperties:
        EventCostOutsideInput._extras(json, 'additional_properties') == null
        ? const {}
        : EventCostOutsideInput._readExtras(
            EventCostOutsideInput._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventCostOutsideInputToJson(
  EventCostOutsideInput instance,
) => <String, dynamic>{
  'amount_kzt': ?EventCostOutsideInput._write_amountKzt(instance.amountKzt),
  'covers': instance.covers,
  'how_paid': instance.howPaid,
};
