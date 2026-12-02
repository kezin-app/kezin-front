import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:equatable/equatable.dart';

/// One page of history, oldest first (the server answers newest first and the
/// mapper turns it around). [hasMore] says an older page exists.
class ChatHistoryPage extends Equatable {
  const ChatHistoryPage({required this.messages, required this.hasMore});

  final List<ChatMessage> messages;
  final bool hasMore;

  @override
  List<Object?> get props => [messages, hasMore];
}
