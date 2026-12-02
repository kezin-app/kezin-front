import 'package:client_chats/src/features/event_chat/domain/entities/chat_live_event.dart';

/// The WebSocket of the contract (`chats_connect_socket`, AD-13): one
/// connection attempt, subscribed to one chat.
abstract interface class ChatSocketGateway {
  /// Connects, subscribes to [chatId] and emits [ChatLiveConnected], then the
  /// frames of the chat. The stream completes when the socket closes and
  /// errors when it cannot connect; it never reconnects by itself. A close
  /// with the code 4403 (account suspended) or a membership revocation
  /// completes it after the matching event.
  Stream<ChatLiveEvent> connect(String chatId);
}
