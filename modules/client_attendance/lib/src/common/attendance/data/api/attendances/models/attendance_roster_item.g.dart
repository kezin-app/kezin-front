// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'attendance_roster_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceRosterItem _$AttendanceRosterItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'person',
      'is_organizer',
      'attended',
      'locked',
      'methods',
      'editable',
    ],
    disallowNullValues: const [
      'person',
      'is_organizer',
      'attended',
      'locked',
      'methods',
      'editable',
    ],
  );
  return AttendanceRosterItem(
    person: PersonRef.fromJson(json['person'] as Map<String, dynamic>),
    isOrganizer: json['is_organizer'] as bool,
    attended: json['attended'] as bool,
    locked: json['locked'] as bool,
    methods: (json['methods'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    editable: json['editable'] as bool,
    additionalProperties:
        AttendanceRosterItem._extras(json, 'additional_properties') == null
        ? const {}
        : AttendanceRosterItem._readExtras(
            AttendanceRosterItem._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$AttendanceRosterItemToJson(
  AttendanceRosterItem instance,
) => <String, dynamic>{
  'person': instance.person.toJson(),
  'is_organizer': instance.isOrganizer,
  'attended': instance.attended,
  'locked': instance.locked,
  'methods': instance.methods,
  'editable': instance.editable,
};
