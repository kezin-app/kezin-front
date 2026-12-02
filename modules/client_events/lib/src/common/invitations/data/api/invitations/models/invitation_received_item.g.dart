// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'invitation_received_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationReceivedItem _$InvitationReceivedItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['invitation_id', 'event', 'sender', 'created_at'],
    disallowNullValues: const [
      'invitation_id',
      'event',
      'sender',
      'created_at',
    ],
  );
  return InvitationReceivedItem(
    invitationId: json['invitation_id'] as String,
    event: EventRef.fromJson(json['event'] as Map<String, dynamic>),
    sender: PersonRef.fromJson(json['sender'] as Map<String, dynamic>),
    createdAt: InvitationReceivedItem._read_createdAt(json['created_at']),
    additionalProperties:
        InvitationReceivedItem._extras(json, 'additional_properties') == null
        ? const {}
        : InvitationReceivedItem._readExtras(
            InvitationReceivedItem._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$InvitationReceivedItemToJson(
  InvitationReceivedItem instance,
) => <String, dynamic>{
  'invitation_id': instance.invitationId,
  'event': instance.event.toJson(),
  'sender': instance.sender.toJson(),
  'created_at': ?InvitationReceivedItem._write_createdAt(instance.createdAt),
};
