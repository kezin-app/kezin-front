// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'place_card_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaceCardPage _$PlaceCardPageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return PlaceCardPage(
    items: (json['items'] as List<dynamic>)
        .map((e) => PlaceCard.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        PlaceCardPage._extras(json, 'additional_properties') == null
        ? const {}
        : PlaceCardPage._readExtras(
            PlaceCardPage._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$PlaceCardPageToJson(PlaceCardPage instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
