// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'attendance_roster_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceRosterPageResponse _$AttendanceRosterPageResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['items', 'pagination'],
    disallowNullValues: const ['items', 'pagination'],
  );
  return AttendanceRosterPageResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => AttendanceRosterItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    pagination: PaginationMeta.fromJson(
      json['pagination'] as Map<String, dynamic>,
    ),
    additionalProperties:
        AttendanceRosterPageResponse._extras(json, 'additional_properties') ==
            null
        ? const {}
        : AttendanceRosterPageResponse._readExtras(
            AttendanceRosterPageResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$AttendanceRosterPageResponseToJson(
  AttendanceRosterPageResponse instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'pagination': instance.pagination.toJson(),
};
