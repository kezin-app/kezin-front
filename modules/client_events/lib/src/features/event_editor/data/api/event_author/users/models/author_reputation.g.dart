// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'author_reputation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthorReputation _$AuthorReputationFromJson(Map<String, dynamic> json) =>
    AuthorReputation(
      attendanceRatePercent: AuthorReputation._read_attendanceRatePercent(
        json['attendance_rate_percent'],
      ),
      additionalProperties:
          AuthorReputation._extras(json, 'additional_properties') == null
          ? const {}
          : AuthorReputation._readExtras(
              AuthorReputation._extras(json, 'additional_properties'),
            ),
    );

Map<String, dynamic> _$AuthorReputationToJson(AuthorReputation instance) =>
    <String, dynamic>{
      'attendance_rate_percent': ?AuthorReputation._write_attendanceRatePercent(
        instance.attendanceRatePercent,
      ),
    };
