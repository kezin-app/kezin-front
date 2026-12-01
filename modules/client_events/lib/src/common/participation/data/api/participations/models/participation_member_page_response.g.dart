// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'participation_member_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParticipationMemberPageResponse _$ParticipationMemberPageResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['items', 'pagination'],
    disallowNullValues: const ['items', 'pagination'],
  );
  return ParticipationMemberPageResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => ParticipationMemberItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    pagination: PaginationMeta.fromJson(
      json['pagination'] as Map<String, dynamic>,
    ),
    additionalProperties:
        ParticipationMemberPageResponse._extras(
              json,
              'additional_properties',
            ) ==
            null
        ? const {}
        : ParticipationMemberPageResponse._readExtras(
            ParticipationMemberPageResponse._extras(
              json,
              'additional_properties',
            ),
          ),
  );
}

Map<String, dynamic> _$ParticipationMemberPageResponseToJson(
  ParticipationMemberPageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'pagination': instance.pagination.toJson(),
};
