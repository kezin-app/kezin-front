// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'meeting_point.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeetingPoint _$MeetingPointFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['address'],
    disallowNullValues: const ['address'],
  );
  return MeetingPoint(
    address: Address.fromJson(json['address'] as Map<String, dynamic>),
    note: json['note'] as String?,
    additionalProperties:
        MeetingPoint._extras(json, 'additional_properties') == null
        ? const {}
        : MeetingPoint._readExtras(
            MeetingPoint._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$MeetingPointToJson(MeetingPoint instance) =>
    <String, dynamic>{
      'address': instance.address.toJson(),
      'note': ?instance.note,
    };
