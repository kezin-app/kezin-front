import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_view.dart';
import 'package:equatable/equatable.dart';

/// What the open chat hears from the server while it is subscribed (contract
/// `ChatSocketServerFrame`, BRQ-09 S1 step 3, AC1) and from the catch-up.
sealed class ChatLiveEvent extends Equatable {
  const ChatLiveEvent();

  @override
  List<Object?> get props => const [];
}

/// The socket is subscribed to the chat.
class ChatLiveConnected extends ChatLiveEvent {
  const ChatLiveConnected();
}

/// The socket dropped; a reconnect follows after a backoff.
class ChatLiveDisconnected extends ChatLiveEvent {
  const ChatLiveDisconnected();
}

/// A new message from another member, or a system line.
class ChatLiveMessage extends ChatLiveEvent {
  const ChatLiveMessage(this.message);

  final ChatMessage message;

  @override
  List<Object?> get props => [message];
}

/// Messages missed while the socket was down, oldest first.
class ChatLiveCaughtUp extends ChatLiveEvent {
  const ChatLiveCaughtUp(this.messages);

  final List<ChatMessage> messages;

  @override
  List<Object?> get props => [messages];
}

/// A moderator removed a message (shown as removed) or it was hidden at
/// triage (dropped from the list), BRQ-09 A11, AC10.
class ChatLiveMessageRemoved extends ChatLiveEvent {
  const ChatLiveMessageRemoved({required this.messageId, required this.hidden});

  final String messageId;
  final bool hidden;

  @override
  List<Object?> get props => [messageId, hidden];
}

/// The chat became read-only or its closing time moved (BRQ-09 R3, AC5).
class ChatLiveStateChanged extends ChatLiveEvent {
  const ChatLiveStateChanged({required this.state, this.readOnlyAt});

  final ChatState state;
  final DateTime? readOnlyAt;

  @override
  List<Object?> get props => [state, readOnlyAt];
}

/// The member left or was removed: access is gone (BRQ-09 A2, AC4).
class ChatLiveMembershipRevoked extends ChatLiveEvent {
  const ChatLiveMembershipRevoked();
}

/// The socket was closed with 4403: the account may not use chats (it left
/// the active status, or the session is restricted). The socket does not
/// reconnect; a send answers the restriction (BRQ-09 A7).
class ChatLiveAccountRestricted extends ChatLiveEvent {
  const ChatLiveAccountRestricted();
}

/// The unread count of a chat of the user changed (BRQ-09 R8; Story 109.3).
class ChatLiveUnreadChanged extends ChatLiveEvent {
  const ChatLiveUnreadChanged({
    required this.chatId,
    required this.eventId,
    required this.unreadCount,
  });

  final String chatId;
  final String eventId;
  final int unreadCount;

  @override
  List<Object?> get props => [chatId, eventId, unreadCount];
}
