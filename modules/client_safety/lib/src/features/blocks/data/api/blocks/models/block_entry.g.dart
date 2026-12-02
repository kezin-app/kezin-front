// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'block_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockEntry _$BlockEntryFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['blocked_user', 'created_at'],
    requiredKeys: const ['blocked_user', 'created_at'],
    disallowNullValues: const ['blocked_user', 'created_at'],
  );
  return BlockEntry(
    blockedUser: PersonRef.fromJson(
      json['blocked_user'] as Map<String, dynamic>,
    ),
    createdAt: BlockEntry._read_createdAt(json['created_at']),
  );
}

Map<String, dynamic> _$BlockEntryToJson(BlockEntry instance) =>
    <String, dynamic>{
      'blocked_user': instance.blockedUser.toJson(),
      'created_at': ?BlockEntry._write_createdAt(instance.createdAt),
    };
