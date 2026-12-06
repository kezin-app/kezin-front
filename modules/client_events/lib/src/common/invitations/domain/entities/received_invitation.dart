import 'package:equatable/equatable.dart';

/// An active invitation to the caller for one event (BRQ-07 S4 step 2). The
/// sender sees nothing about what the invitee does with it (R9).
class ReceivedInvitation extends Equatable {
  const ReceivedInvitation({
    required this.invitationId,
    required this.eventId,
    required this.senderId,
    required this.senderName,
  });

  final String invitationId;
  final String eventId;
  final String senderId;
  final String senderName;

  @override
  List<Object?> get props => [invitationId, eventId, senderId, senderName];
}
