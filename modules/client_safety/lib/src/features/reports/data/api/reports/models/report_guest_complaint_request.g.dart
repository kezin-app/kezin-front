// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_guest_complaint_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportGuestComplaintRequest _$ReportGuestComplaintRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'email',
      'target_type',
      'event_id',
      'category',
      'description',
      'happened_offline',
      'offline_date',
    ],
    requiredKeys: const [
      'email',
      'target_type',
      'event_id',
      'category',
      'description',
      'happened_offline',
      'offline_date',
    ],
    disallowNullValues: const [
      'email',
      'target_type',
      'category',
      'description',
      'happened_offline',
    ],
  );
  return ReportGuestComplaintRequest(
    email: json['email'] as String,
    targetType: ReportGuestComplaintRequest._read_targetType(
      json['target_type'],
    ),
    eventId: json['event_id'] as String?,
    category: ReportGuestComplaintRequest._read_category(json['category']),
    description: json['description'] as String,
    happenedOffline: json['happened_offline'] as bool,
    offlineDate: json['offline_date'] as String?,
  );
}

Map<String, dynamic> _$ReportGuestComplaintRequestToJson(
  ReportGuestComplaintRequest instance,
) => <String, dynamic>{
  'email': instance.email,
  'target_type': ?ReportGuestComplaintRequest._write_targetType(
    instance.targetType,
  ),
  'event_id': instance.eventId,
  'category': ?ReportGuestComplaintRequest._write_category(instance.category),
  'description': instance.description,
  'happened_offline': instance.happenedOffline,
  'offline_date': instance.offlineDate,
};
