import 'package:equatable/equatable.dart';

class SendInvitationsParams extends Equatable {
  const SendInvitationsParams(this.eventId, this.recipientUserIds);

  final String eventId;
  final List<String> recipientUserIds;

  @override
  List<Object?> get props => [eventId, recipientUserIds];
}
