import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_view.dart';
import 'package:equatable/equatable.dart';

/// What opening a chat gives the screen: the chat, the latest messages with
/// the messages still waiting to be sent, and whether older ones exist.
class ChatSnapshot extends Equatable {
  const ChatSnapshot({
    required this.chat,
    required this.messages,
    required this.hasMoreOlder,
  });

  final ChatView chat;
  final List<ChatMessage> messages;
  final bool hasMoreOlder;

  @override
  List<Object?> get props => [chat, messages, hasMoreOlder];
}
