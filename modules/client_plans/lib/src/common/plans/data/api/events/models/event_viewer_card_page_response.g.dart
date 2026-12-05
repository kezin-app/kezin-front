// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'event_viewer_card_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventViewerCardPageResponse _$EventViewerCardPageResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['items', 'pagination'],
    disallowNullValues: const ['items', 'pagination'],
  );
  return EventViewerCardPageResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => EventViewerCard.fromJson(e as Map<String, dynamic>))
        .toList(),
    pagination: PaginationMeta.fromJson(
      json['pagination'] as Map<String, dynamic>,
    ),
    additionalProperties:
        EventViewerCardPageResponse._extras(json, 'additional_properties') ==
            null
        ? const {}
        : EventViewerCardPageResponse._readExtras(
            EventViewerCardPageResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$EventViewerCardPageResponseToJson(
  EventViewerCardPageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'pagination': instance.pagination.toJson(),
};
