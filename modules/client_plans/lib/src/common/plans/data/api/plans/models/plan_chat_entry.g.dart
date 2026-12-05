// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'plan_chat_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlanChatEntry _$PlanChatEntryFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['chat_id', 'unread_count', 'read_only'],
    disallowNullValues: const ['chat_id', 'read_only'],
  );
  return PlanChatEntry(
    chatId: json['chat_id'] as String,
    unreadCount: PlanChatEntry._read_unreadCount(json['unread_count']),
    readOnly: json['read_only'] as bool,
    additionalProperties:
        PlanChatEntry._extras(json, 'additional_properties') == null
        ? const {}
        : PlanChatEntry._readExtras(
            PlanChatEntry._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$PlanChatEntryToJson(PlanChatEntry instance) =>
    <String, dynamic>{
      'chat_id': instance.chatId,
      'unread_count': PlanChatEntry._write_unreadCount(instance.unreadCount),
      'read_only': instance.readOnly,
    };
