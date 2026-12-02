// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'pending_scan_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PendingScanModel _$PendingScanModelFromJson(Map<String, dynamic> json) =>
    PendingScanModel(
      id: json['id'] as String,
      eventId: json['event_id'] as String,
      token: json['token'] as String,
      joinAndCheckIn: json['join_and_check_in'] as bool,
      scannedAt: DateTime.parse(json['scanned_at'] as String),
    );

Map<String, dynamic> _$PendingScanModelToJson(PendingScanModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'event_id': instance.eventId,
      'token': instance.token,
      'join_and_check_in': instance.joinAndCheckIn,
      'scanned_at': instance.scannedAt.toIso8601String(),
    };
