// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'attendance_me_window.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceMeWindow _$AttendanceMeWindowFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['valid_from', 'valid_to'],
    disallowNullValues: const ['valid_from', 'valid_to'],
  );
  return AttendanceMeWindow(
    validFrom: AttendanceMeWindow._read_validFrom(json['valid_from']),
    validTo: AttendanceMeWindow._read_validTo(json['valid_to']),
    additionalProperties:
        AttendanceMeWindow._extras(json, 'additional_properties') == null
        ? const {}
        : AttendanceMeWindow._readExtras(
            AttendanceMeWindow._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$AttendanceMeWindowToJson(AttendanceMeWindow instance) =>
    <String, dynamic>{
      'valid_from': ?AttendanceMeWindow._write_validFrom(instance.validFrom),
      'valid_to': ?AttendanceMeWindow._write_validTo(instance.validTo),
    };
