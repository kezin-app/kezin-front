import 'package:client_chats/src/features/event_chat/data/mappers/chat_mapper.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_live_event.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_view.dart';
import 'package:core/core.dart';

/// Reads one JSON text frame of the contract's `ChatSocketServerFrame`. Frames
/// the app does not use (ready, pong, acks, errors) and unknown ones read as
/// null.
abstract final class ChatFrameMapper {
  static ChatLiveEvent? parse(DataMap frame) {
    switch (frame['type']) {
      case 'subscribed':
        return const ChatLiveConnected();
      case 'message_created':
        final message = (frame['message'] as Map?)?.cast<String, Object?>();
        final parsed = message == null ? null : ChatMapper.message(message);
        if (parsed == null) return null;
        return ChatLiveMessage(parsed);
      case 'message_removed':
        final id = frame['message_id'];
        if (id is! String) return null;
        return ChatLiveMessageRemoved(
          messageId: id,
          hidden: frame['visibility'] == 'hidden',
        );
      case 'chat_state_changed':
        return ChatLiveStateChanged(
          state: ChatState.fromKey(frame['state'] as String?),
          readOnlyAt: DateTime.tryParse('${frame['read_only_at']}')?.toUtc(),
        );
      case 'membership_revoked':
        return const ChatLiveMembershipRevoked();
      case 'unread_changed':
        final chatId = frame['chat_id'];
        final eventId = frame['event_id'];
        final count = frame['unread_count'];
        if (chatId is! String || eventId is! String || count is! int) {
          return null;
        }
        return ChatLiveUnreadChanged(
          chatId: chatId,
          eventId: eventId,
          unreadCount: count,
        );
    }
    return null;
  }
}
