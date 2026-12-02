part of 'chat_bloc.dart';

sealed class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened (or the user tapped "Retry" after a failed load).
class ChatStarted extends ChatEvent {
  const ChatStarted();
}

/// The list reached its oldest message.
class ChatOlderRequested extends ChatEvent {
  const ChatOlderRequested();
}

class ChatSendPressed extends ChatEvent {
  const ChatSendPressed(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

/// "Not sent - retry" on the message with [clientMessageId].
class ChatRetryPressed extends ChatEvent {
  const ChatRetryPressed(this.clientMessageId);

  final String clientMessageId;

  @override
  List<Object?> get props => [clientMessageId];
}

/// The screen showed the one-shot notice.
class ChatNoticeShown extends ChatEvent {
  const ChatNoticeShown();
}
