// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'join_request_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JoinRequestPage _$JoinRequestPageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return JoinRequestPage(
    items: (json['items'] as List<dynamic>)
        .map((e) => JoinRequestItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        JoinRequestPage._extras(json, 'additional_properties') == null
        ? const {}
        : JoinRequestPage._readExtras(
            JoinRequestPage._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$JoinRequestPageToJson(JoinRequestPage instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
