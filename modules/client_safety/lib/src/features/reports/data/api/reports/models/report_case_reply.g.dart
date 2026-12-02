// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_case_reply.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportCaseReply _$ReportCaseReplyFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['text', 'replied_at', 'outcome', 'appeal_outcome'],
    requiredKeys: const ['text', 'replied_at', 'outcome', 'appeal_outcome'],
    disallowNullValues: const ['text', 'replied_at'],
  );
  return ReportCaseReply(
    text: json['text'] as String,
    repliedAt: ReportCaseReply._read_repliedAt(json['replied_at']),
    outcome: ReportCaseReply._read_outcome(json['outcome']),
    appealOutcome: ReportCaseReply._read_appealOutcome(json['appeal_outcome']),
  );
}

Map<String, dynamic> _$ReportCaseReplyToJson(ReportCaseReply instance) =>
    <String, dynamic>{
      'text': instance.text,
      'replied_at': ?ReportCaseReply._write_repliedAt(instance.repliedAt),
      'outcome': ReportCaseReply._write_outcome(instance.outcome),
      'appeal_outcome': ReportCaseReply._write_appealOutcome(
        instance.appealOutcome,
      ),
    };
