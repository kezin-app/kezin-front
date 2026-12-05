// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'block_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockCreateRequest _$BlockCreateRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['user_id'],
    requiredKeys: const ['user_id'],
    disallowNullValues: const ['user_id'],
  );
  return BlockCreateRequest(userId: json['user_id'] as String);
}

Map<String, dynamic> _$BlockCreateRequestToJson(BlockCreateRequest instance) =>
    <String, dynamic>{'user_id': instance.userId};
