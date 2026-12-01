// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'pagination_meta.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaginationMeta _$PaginationMetaFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['page', 'has_next'],
    disallowNullValues: const ['page', 'has_next'],
  );
  return PaginationMeta(
    page: PaginationMeta._read_page(json['page']),
    hasNext: json['has_next'] as bool,
    additionalProperties:
        PaginationMeta._extras(json, 'additional_properties') == null
        ? const {}
        : PaginationMeta._readExtras(
            PaginationMeta._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$PaginationMetaToJson(PaginationMeta instance) =>
    <String, dynamic>{
      'page': ?PaginationMeta._write_page(instance.page),
      'has_next': instance.hasNext,
    };
