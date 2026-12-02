// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'invitation_candidate_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationCandidateItem _$InvitationCandidateItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['person', 'already_member', 'already_invited'],
    disallowNullValues: const ['person', 'already_member', 'already_invited'],
  );
  return InvitationCandidateItem(
    person: PersonRef.fromJson(json['person'] as Map<String, dynamic>),
    alreadyMember: json['already_member'] as bool,
    alreadyInvited: json['already_invited'] as bool,
    additionalProperties:
        InvitationCandidateItem._extras(json, 'additional_properties') == null
        ? const {}
        : InvitationCandidateItem._readExtras(
            InvitationCandidateItem._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$InvitationCandidateItemToJson(
  InvitationCandidateItem instance,
) => <String, dynamic>{
  'person': instance.person.toJson(),
  'already_member': instance.alreadyMember,
  'already_invited': instance.alreadyInvited,
};
