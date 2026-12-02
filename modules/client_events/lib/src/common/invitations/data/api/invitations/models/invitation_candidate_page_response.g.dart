// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'invitation_candidate_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationCandidatePageResponse _$InvitationCandidatePageResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['items', 'pagination'],
    disallowNullValues: const ['items', 'pagination'],
  );
  return InvitationCandidatePageResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => InvitationCandidateItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    pagination: PaginationMeta.fromJson(
      json['pagination'] as Map<String, dynamic>,
    ),
    additionalProperties:
        InvitationCandidatePageResponse._extras(
              json,
              'additional_properties',
            ) ==
            null
        ? const {}
        : InvitationCandidatePageResponse._readExtras(
            InvitationCandidatePageResponse._extras(
              json,
              'additional_properties',
            ),
          ),
  );
}

Map<String, dynamic> _$InvitationCandidatePageResponseToJson(
  InvitationCandidatePageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'pagination': instance.pagination.toJson(),
};
