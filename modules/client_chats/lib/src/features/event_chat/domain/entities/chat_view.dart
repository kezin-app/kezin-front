import 'package:equatable/equatable.dart';

/// The chat's state (contract `ChatState`, BRQ-09 4.6), read from a plain
/// string so an unknown value never fails the chat.
enum ChatState {
  open,
  readOnly;

  static ChatState fromKey(String? key) => key == 'read_only' ? readOnly : open;
}

/// The caller's role in the chat (BRQ-09 4.2).
enum ChatMemberRole {
  organizer,
  participant;

  static ChatMemberRole fromKey(String? key) =>
      key == 'organizer' ? organizer : participant;
}

/// The event chat as one member sees it (contract `ChatResponse`, BRQ-09 S1,
/// A3, A7, A10, R3, R8).
class ChatView extends Equatable {
  const ChatView({
    required this.chatId,
    required this.eventId,
    required this.eventTitle,
    required this.state,
    required this.myRole,
    required this.canWrite,
    required this.organizerBlocked,
    required this.unreadCount,
    this.readOnlyAt,
    this.lastReadMessageId,
  });

  final String chatId;
  final String eventId;
  final String eventTitle;
  final ChatState state;

  /// When the chat becomes (or became) read-only.
  final DateTime? readOnlyAt;
  final ChatMemberRole myRole;

  /// False while the chat is closed (`block_reason` `chat_closed`, AC5).
  final bool canWrite;

  /// The caller blocked the Organizer: the banner of A10 shows.
  final bool organizerBlocked;
  final int unreadCount;
  final String? lastReadMessageId;

  ChatView copyWith({
    ChatState? state,
    DateTime? readOnlyAt,
    bool? canWrite,
    int? unreadCount,
    String? lastReadMessageId,
  }) => ChatView(
    chatId: chatId,
    eventId: eventId,
    eventTitle: eventTitle,
    state: state ?? this.state,
    readOnlyAt: readOnlyAt ?? this.readOnlyAt,
    myRole: myRole,
    canWrite: canWrite ?? this.canWrite,
    organizerBlocked: organizerBlocked,
    unreadCount: unreadCount ?? this.unreadCount,
    lastReadMessageId: lastReadMessageId ?? this.lastReadMessageId,
  );

  @override
  List<Object?> get props => [
    chatId,
    eventId,
    eventTitle,
    state,
    readOnlyAt,
    myRole,
    canWrite,
    organizerBlocked,
    unreadCount,
    lastReadMessageId,
  ];
}
