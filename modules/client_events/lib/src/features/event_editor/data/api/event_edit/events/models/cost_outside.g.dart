// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'cost_outside.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CostOutside _$CostOutsideFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['amount_kzt', 'covers', 'how_paid'],
    disallowNullValues: const ['amount_kzt', 'covers'],
  );
  return CostOutside(
    amountKzt: CostOutside._read_amountKzt(json['amount_kzt']),
    covers: json['covers'] as String,
    howPaid: json['how_paid'] as String?,
    additionalProperties:
        CostOutside._extras(json, 'additional_properties') == null
        ? const {}
        : CostOutside._readExtras(
            CostOutside._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$CostOutsideToJson(CostOutside instance) =>
    <String, dynamic>{
      'amount_kzt': ?CostOutside._write_amountKzt(instance.amountKzt),
      'covers': instance.covers,
      'how_paid': instance.howPaid,
    };
