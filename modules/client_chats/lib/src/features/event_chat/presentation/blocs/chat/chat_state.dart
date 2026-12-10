part of 'chat_bloc.dart';

enum ChatLoadStatus { loading, ready, failed }

/// A one-shot message under the composer.
enum ChatNoticeKind { rateLimited, readOnly, notSent }

class ChatNotice extends Equatable {
  const ChatNotice(this.kind, {this.until});

  final ChatNoticeKind kind;
  final DateTime? until;

  @override
  List<Object?> get props => [kind, until];
}

class ChatBlocState extends Equatable {
  const ChatBlocState({
    this.status = ChatLoadStatus.loading,
    this.failure,
    this.chat,
    this.messages = const [],
    this.hasMoreOlder = false,
    this.loadingOlder = false,
    this.notice,
    this.restrictedUntil,
    this.retrying = false,
    this.resendingKey,
  });

  final ChatLoadStatus status;
  final Failure? failure;
  final ChatView? chat;

  /// Oldest first.
  final List<ChatMessage> messages;
  final bool hasMoreOlder;
  final bool loadingOlder;
  final ChatNotice? notice;

  /// The account may not write in chats until then (BRQ-09 A7).
  final DateTime? restrictedUntil;

  /// A retry after a failed load runs: the error stays on screen and its
  /// Retry button shows its loading state.
  final bool retrying;

  /// The key of the failed message whose Retry runs now: its Retry button
  /// shows its loading state.
  final String? resendingKey;

  /// A new message of the member is on its way (the send button loads). A
  /// resend started by Retry loads its own Retry button instead.
  bool get sending => messages.any(
    (message) =>
        message is ChatUserMessage &&
        message.delivery == ChatDelivery.sending &&
        message.clientMessageId != resendingKey,
  );

  ChatBlocState copyWith({
    ChatLoadStatus? status,
    Failure? failure,
    ChatView? chat,
    List<ChatMessage>? messages,
    bool? hasMoreOlder,
    bool? loadingOlder,
    ChatNotice? notice,
    bool clearNotice = false,
    DateTime? restrictedUntil,
    bool? retrying,
    String? resendingKey,
    bool clearResendingKey = false,
  }) => ChatBlocState(
    status: status ?? this.status,
    failure: status == ChatLoadStatus.ready ? null : failure ?? this.failure,
    chat: chat ?? this.chat,
    messages: messages ?? this.messages,
    hasMoreOlder: hasMoreOlder ?? this.hasMoreOlder,
    loadingOlder: loadingOlder ?? this.loadingOlder,
    notice: clearNotice ? null : notice ?? this.notice,
    restrictedUntil: restrictedUntil ?? this.restrictedUntil,
    retrying: retrying ?? this.retrying,
    resendingKey: clearResendingKey ? null : resendingKey ?? this.resendingKey,
  );

  @override
  List<Object?> get props => [
    status,
    failure,
    chat,
    messages,
    hasMoreOlder,
    loadingOlder,
    notice,
    restrictedUntil,
    retrying,
    resendingKey,
  ];
}
