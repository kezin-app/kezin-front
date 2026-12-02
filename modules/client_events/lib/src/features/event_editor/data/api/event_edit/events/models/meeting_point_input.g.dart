// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'meeting_point_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeetingPointInput _$MeetingPointInputFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['address', 'note'],
    disallowNullValues: const ['address'],
  );
  return MeetingPointInput(
    address: Address.fromJson(json['address'] as Map<String, dynamic>),
    note: json['note'] as String?,
    additionalProperties:
        MeetingPointInput._extras(json, 'additional_properties') == null
        ? const {}
        : MeetingPointInput._readExtras(
            MeetingPointInput._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$MeetingPointInputToJson(MeetingPointInput instance) =>
    <String, dynamic>{
      'address': instance.address.toJson(),
      'note': instance.note,
    };
