// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'block_entry_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockEntryPageResponse _$BlockEntryPageResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['items', 'pagination'],
    requiredKeys: const ['items', 'pagination'],
    disallowNullValues: const ['items', 'pagination'],
  );
  return BlockEntryPageResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => BlockEntry.fromJson(e as Map<String, dynamic>))
        .toList(),
    pagination: PaginationMeta.fromJson(
      json['pagination'] as Map<String, dynamic>,
    ),
  );
}

Map<String, dynamic> _$BlockEntryPageResponseToJson(
  BlockEntryPageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'pagination': instance.pagination.toJson(),
};
