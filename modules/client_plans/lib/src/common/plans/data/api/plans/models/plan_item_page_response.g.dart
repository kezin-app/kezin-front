// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'plan_item_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlanItemPageResponse _$PlanItemPageResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['items', 'pagination'],
    disallowNullValues: const ['items', 'pagination'],
  );
  return PlanItemPageResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => PlanItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    pagination: PaginationMeta.fromJson(
      json['pagination'] as Map<String, dynamic>,
    ),
    additionalProperties:
        PlanItemPageResponse._extras(json, 'additional_properties') == null
        ? const {}
        : PlanItemPageResponse._readExtras(
            PlanItemPageResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$PlanItemPageResponseToJson(
  PlanItemPageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'pagination': instance.pagination.toJson(),
};
