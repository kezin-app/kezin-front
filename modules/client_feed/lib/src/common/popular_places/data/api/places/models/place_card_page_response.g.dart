// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'place_card_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaceCardPageResponse _$PlaceCardPageResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return PlaceCardPageResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => PlaceCard.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        PlaceCardPageResponse._extras(json, 'additional_properties') == null
        ? const {}
        : PlaceCardPageResponse._readExtras(
            PlaceCardPageResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$PlaceCardPageResponseToJson(
  PlaceCardPageResponse instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
