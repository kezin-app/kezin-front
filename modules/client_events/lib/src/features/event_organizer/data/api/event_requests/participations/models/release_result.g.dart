// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'release_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReleaseResult _$ReleaseResultFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['released_count', 'promoted_count'],
    disallowNullValues: const ['released_count', 'promoted_count'],
  );
  return ReleaseResult(
    releasedCount: ReleaseResult._read_releasedCount(json['released_count']),
    promotedCount: ReleaseResult._read_promotedCount(json['promoted_count']),
    additionalProperties:
        ReleaseResult._extras(json, 'additional_properties') == null
        ? const {}
        : ReleaseResult._readExtras(
            ReleaseResult._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$ReleaseResultToJson(
  ReleaseResult instance,
) => <String, dynamic>{
  'released_count': ?ReleaseResult._write_releasedCount(instance.releasedCount),
  'promoted_count': ?ReleaseResult._write_promotedCount(instance.promotedCount),
};
