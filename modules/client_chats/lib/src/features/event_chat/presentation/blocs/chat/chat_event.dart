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

/// The person came back from a page opened over the chat, such as "Block":
/// what the server shows them may differ now (BRQ-09 AC7).
class ChatReturned extends ChatEvent {
  const ChatReturned();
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

/// The chat is on screen and the app is in the foreground: connect.
class ChatLiveStarted extends ChatEvent {
  const ChatLiveStarted();
}

/// The app went to the background (or the screen closed): disconnect.
class ChatLiveStopped extends ChatEvent {
  const ChatLiveStopped();
}

class ChatLiveReceived extends ChatEvent {
  const ChatLiveReceived(this.event);

  final ChatLiveEvent event;

  @override
  List<Object?> get props => [event];
}
