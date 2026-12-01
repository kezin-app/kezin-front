// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'participation_time_window.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParticipationTimeWindow _$ParticipationTimeWindowFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['opens_at', 'closes_at'],
    disallowNullValues: const ['opens_at', 'closes_at'],
  );
  return ParticipationTimeWindow(
    opensAt: ParticipationTimeWindow._read_opensAt(json['opens_at']),
    closesAt: ParticipationTimeWindow._read_closesAt(json['closes_at']),
    additionalProperties:
        ParticipationTimeWindow._extras(json, 'additional_properties') == null
        ? const {}
        : ParticipationTimeWindow._readExtras(
            ParticipationTimeWindow._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$ParticipationTimeWindowToJson(
  ParticipationTimeWindow instance,
) => <String, dynamic>{
  'opens_at': ?ParticipationTimeWindow._write_opensAt(instance.opensAt),
  'closes_at': ?ParticipationTimeWindow._write_closesAt(instance.closesAt),
};
