// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'waitlist_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WaitlistPage _$WaitlistPageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return WaitlistPage(
    items: (json['items'] as List<dynamic>)
        .map((e) => WaitlistItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        WaitlistPage._extras(json, 'additional_properties') == null
        ? const {}
        : WaitlistPage._readExtras(
            WaitlistPage._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$WaitlistPageToJson(WaitlistPage instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
