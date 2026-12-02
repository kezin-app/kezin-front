import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';

/// Adds [incoming] to [current] without duplicates (by message id; an
/// incoming message replaces the one it matches) and keeps the list oldest
/// first (BRQ-09 S1 step 3; Story 109.2).
List<ChatMessage> mergeMessages(
  List<ChatMessage> current,
  Iterable<ChatMessage> incoming,
) {
  final byId = <String, ChatMessage>{
    for (final message in current) message.messageId: message,
    for (final message in incoming) message.messageId: message,
  };
  final merged = byId.values.toList();
  // `List.sort` is not stable: break ties by the order the ids came in.
  final order = {for (final (i, id) in byId.keys.indexed) id: i};
  merged.sort((a, b) {
    final byTime = a.createdAt.compareTo(b.createdAt);
    return byTime != 0
        ? byTime
        : (order[a.messageId] ?? 0).compareTo(order[b.messageId] ?? 0);
  });
  return merged;
}

/// The newest message the server stored, for the catch-up after a reconnect;
/// null while only unsent messages are shown.
DateTime? newestStoredAt(List<ChatMessage> messages) {
  DateTime? newest;
  for (final message in messages) {
    if (message is ChatUserMessage && message.delivery != ChatDelivery.sent) {
      continue;
    }
    if (newest == null || message.createdAt.isAfter(newest)) {
      newest = message.createdAt;
    }
  }
  return newest;
}
