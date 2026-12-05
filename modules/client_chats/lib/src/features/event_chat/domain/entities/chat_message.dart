import 'package:equatable/equatable.dart';

/// Where an own message stands (BRQ-09 S1 step 2, A4): "Sending", "Sent" or
/// "not sent - retry".
enum ChatDelivery { sending, sent, failed }

/// One item of the chat history (contract `ChatMessage`).
sealed class ChatMessage extends Equatable {
  const ChatMessage({
    required this.messageId,
    required this.createdAt,
  });

  final String messageId;
  final DateTime createdAt;
}

/// A visible text message. [authorName] is "Deleted user" for a deleted
/// account, localized by the server (BRQ-09 A11).
class ChatUserMessage extends ChatMessage {
  const ChatUserMessage({
    required super.messageId,
    required super.createdAt,
    required this.authorName,
    required this.authorIsOrganizer,
    required this.isOwn,
    required this.text,
    required this.containsLink,
    this.authorId,
    this.clientMessageId,
    this.delivery = ChatDelivery.sent,
  });

  final String authorName;

  /// The author's user id, for the report and block actions (BRQ-09 S2, S3);
  /// null when the server sent none.
  final String? authorId;
  final bool authorIsOrganizer;
  final bool isOwn;
  final String text;

  /// The text has a URL: "Check links before opening" shows (BRQ-09 R2).
  final bool containsLink;

  /// The key the message was sent with; null for another member's message
  /// the server delivered without one.
  final String? clientMessageId;
  final ChatDelivery delivery;

  ChatUserMessage withDelivery(ChatDelivery delivery) => ChatUserMessage(
    messageId: messageId,
    createdAt: createdAt,
    authorName: authorName,
    authorId: authorId,
    authorIsOrganizer: authorIsOrganizer,
    isOwn: isOwn,
    text: text,
    containsLink: containsLink,
    clientMessageId: clientMessageId,
    delivery: delivery,
  );

  @override
  List<Object?> get props => [
    messageId,
    createdAt,
    authorName,
    authorId,
    authorIsOrganizer,
    isOwn,
    text,
    containsLink,
    clientMessageId,
    delivery,
  ];
}

/// A message a moderator removed; the text is never returned (BRQ-09 A11).
class ChatRemovedMessage extends ChatMessage {
  const ChatRemovedMessage({
    required super.messageId,
    required super.createdAt,
    required this.isOwn,
  });

  final bool isOwn;

  @override
  List<Object?> get props => [messageId, createdAt, isOwn];
}

/// A line the server posts, such as "Event cancelled" (BRQ-09 A3).
class ChatSystemMessage extends ChatMessage {
  const ChatSystemMessage({
    required super.messageId,
    required super.createdAt,
    required this.text,
  });

  final String text;

  @override
  List<Object?> get props => [messageId, createdAt, text];
}
