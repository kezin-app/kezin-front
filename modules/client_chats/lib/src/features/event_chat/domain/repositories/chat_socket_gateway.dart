import 'package:client_chats/src/features/event_chat/domain/entities/chat_live_event.dart';
import 'package:core/core.dart';

/// The chat WebSocket of the contract (`chats_connect_socket`, AD-13): one
/// socket for the app, with a subscription per watched chat.
abstract interface class ChatSocketGateway {
  /// Subscribes to [chatId] on the shared socket. Emits [ChatLiveConnected]
  /// on every (re)subscription, then the frames of the chat and the
  /// [ChatLiveUnreadChanged] of every chat of the user; after a drop emits
  /// [ChatLiveDisconnected] and reconnects by itself. The stream never
  /// errors. It completes after [ChatLiveMembershipRevoked] (the member lost
  /// access to this chat) or [ChatLiveAccountRestricted] (close code 4403)
  /// and otherwise runs until it is cancelled.
  StreamEither<ChatLiveEvent> watch(String chatId);
}
