import 'package:client_chats/src/features/event_chat/domain/entities/chat_history_page.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_view.dart';
import 'package:core/core.dart';

/// The `chats_*` operations of the contract (BRQ-09).
abstract interface class ChatRepository {
  /// `chats_get_chat_by_event`.
  FutureEither<ChatView> getByEvent(String eventId);

  /// `chats_list_messages`: the latest [limit] messages, or the [limit]
  /// messages before [before] (older page), or those after [after]
  /// (catch-up). The page is oldest first.
  FutureEither<ChatHistoryPage> listMessages(
    String chatId, {
    int limit = 50,
    DateTime? before,
    DateTime? after,
  });

  /// `chats_send_message`; [clientMessageId] is the `Idempotency-Key`.
  FutureEither<ChatUserMessage> sendMessage(
    String chatId, {
    required String clientMessageId,
    required String text,
  });

  /// `chats_update_read_marker`: returns the chat's new unread count.
  FutureEither<int> updateReadMarker(String chatId, String lastReadMessageId);

  /// `plans_get_badge`: the unread chat messages over all events.
  FutureEither<int> getUnreadTotal();
}
