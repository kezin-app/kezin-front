import 'package:client_chats/src/features/event_chat/domain/entities/chat_history_page.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_view.dart';
import 'package:core/core.dart';

/// Reads the contract's `ChatResponse` and `ChatMessage` JSON. An unknown
/// `kind` is dropped, so a newer server never breaks an older app.
abstract final class ChatMapper {
  static ChatView view(DataMap json) {
    final event = (json['event'] as Map?)?.cast<String, Object?>() ?? const {};
    final composer =
        (json['composer'] as Map?)?.cast<String, Object?>() ?? const {};
    return ChatView(
      chatId: (json['chat_id'] ?? '') as String,
      eventId: (event['event_id'] ?? '') as String,
      eventTitle: (event['title'] ?? '') as String,
      state: ChatState.fromKey(json['state'] as String?),
      readOnlyAt: _time(json['read_only_at']),
      myRole: ChatMemberRole.fromKey(json['my_role'] as String?),
      canWrite: composer['can_write'] as bool? ?? false,
      organizerBlocked: json['organizer_blocked'] as bool? ?? false,
      unreadCount: json['unread_count'] as int? ?? 0,
      lastReadMessageId: json['last_read_message_id'] as String?,
    );
  }

  /// A page answered newest first; the result is oldest first.
  static ChatHistoryPage page(DataMap json, {required bool newestFirst}) {
    final items = (json['items'] as List? ?? const [])
        .whereType<Map<dynamic, dynamic>>()
        .map((item) => message(item.cast<String, Object?>()))
        .whereType<ChatMessage>()
        .toList();
    final pagination =
        (json['pagination'] as Map?)?.cast<String, Object?>() ?? const {};
    return ChatHistoryPage(
      messages: newestFirst ? items.reversed.toList() : items,
      hasMore: pagination['has_next'] as bool? ?? false,
    );
  }

  static ChatMessage? message(Map<String, Object?> json) {
    final id = json['message_id'];
    final createdAt = _time(json['created_at']);
    if (id is! String || createdAt == null) return null;
    return switch (json['kind']) {
      'user' => userMessage(json),
      'removed_by_moderator' => ChatRemovedMessage(
        messageId: id,
        createdAt: createdAt,
        isOwn: json['is_own'] as bool? ?? false,
      ),
      'system' => ChatSystemMessage(
        messageId: id,
        createdAt: createdAt,
        text: json['text'] as String? ?? '',
      ),
      _ => null,
    };
  }

  static ChatUserMessage? userMessage(Map<String, Object?> json) {
    final id = json['message_id'];
    final createdAt = _time(json['created_at']);
    if (id is! String || createdAt == null) return null;
    final author = (json['author'] as Map?)?.cast<String, Object?>();
    return ChatUserMessage(
      messageId: id,
      createdAt: createdAt,
      authorName: (author?['display_name'] ?? '') as String,
      authorId: author?['user_id'] as String?,
      authorIsOrganizer: json['author_is_organizer'] as bool? ?? false,
      isOwn: json['is_own'] as bool? ?? false,
      text: json['text'] as String? ?? '',
      containsLink: json['contains_link'] as bool? ?? false,
    );
  }

  static DateTime? _time(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toUtc() : null;
}
