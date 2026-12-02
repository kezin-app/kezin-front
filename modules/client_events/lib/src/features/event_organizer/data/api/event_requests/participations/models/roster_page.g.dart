// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'roster_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RosterPage _$RosterPageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return RosterPage(
    items: (json['items'] as List<dynamic>)
        .map((e) => RosterItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        RosterPage._extras(json, 'additional_properties') == null
        ? const {}
        : RosterPage._readExtras(
            RosterPage._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$RosterPageToJson(RosterPage instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
