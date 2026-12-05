import 'package:client_chats/src/features/event_chat/domain/entities/chat_live_event.dart';
import 'package:core/core.dart';

/// The WebSocket of the contract (`chats_connect_socket`, AD-13), kept
/// open for one chat.
abstract interface class ChatSocketGateway {
  /// Connects and subscribes to [chatId]. Emits [ChatLiveConnected] on every
  /// (re)connect, then the frames of the chat; after a drop or a refused
  /// connection emits [ChatLiveDisconnected] and reconnects with a growing
  /// backoff. The stream never errors; a failure comes as a `Left`. It
  /// completes after [ChatLiveMembershipRevoked] (a revocation, or a close
  /// with the code 4403 for a suspended account) and otherwise runs until it
  /// is cancelled.
  StreamEither<ChatLiveEvent> watch(String chatId);
}
