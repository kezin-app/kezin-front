// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_gender_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserGenderUpdateRequest _$UserGenderUpdateRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['gender'],
    requiredKeys: const ['gender'],
    disallowNullValues: const ['gender'],
  );
  return UserGenderUpdateRequest(
    gender: UserGenderUpdateRequest._read_gender(json['gender']),
  );
}

Map<String, dynamic> _$UserGenderUpdateRequestToJson(
  UserGenderUpdateRequest instance,
) => <String, dynamic>{
  'gender': ?UserGenderUpdateRequest._write_gender(instance.gender),
};
