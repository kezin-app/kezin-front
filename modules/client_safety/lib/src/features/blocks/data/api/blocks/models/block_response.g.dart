// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'block_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockResponse _$BlockResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['blocked_user', 'created_at'],
    requiredKeys: const ['blocked_user', 'created_at'],
    disallowNullValues: const ['blocked_user', 'created_at'],
  );
  return BlockResponse(
    blockedUser: PersonRef.fromJson(
      json['blocked_user'] as Map<String, dynamic>,
    ),
    createdAt: BlockResponse._read_createdAt(json['created_at']),
  );
}

Map<String, dynamic> _$BlockResponseToJson(BlockResponse instance) =>
    <String, dynamic>{
      'blocked_user': instance.blockedUser.toJson(),
      'created_at': ?BlockResponse._write_createdAt(instance.createdAt),
    };
