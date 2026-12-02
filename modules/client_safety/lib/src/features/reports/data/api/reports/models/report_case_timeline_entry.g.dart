// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_case_timeline_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportCaseTimelineEntry _$ReportCaseTimelineEntryFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['status', 'occurred_at'],
    requiredKeys: const ['status', 'occurred_at'],
    disallowNullValues: const ['status', 'occurred_at'],
  );
  return ReportCaseTimelineEntry(
    status: ReportCaseTimelineEntry._read_status(json['status']),
    occurredAt: ReportCaseTimelineEntry._read_occurredAt(json['occurred_at']),
  );
}

Map<String, dynamic> _$ReportCaseTimelineEntryToJson(
  ReportCaseTimelineEntry instance,
) => <String, dynamic>{
  'status': ?ReportCaseTimelineEntry._write_status(instance.status),
  'occurred_at': ?ReportCaseTimelineEntry._write_occurredAt(
    instance.occurredAt,
  ),
};
