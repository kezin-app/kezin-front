import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_live_event.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_view.dart';
import 'package:client_chats/src/features/event_chat/domain/failures/chat_failure.dart';
import 'package:client_chats/src/features/event_chat/domain/rules/merge_messages.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/load_older_messages_use_case.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/mark_chat_read_use_case.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/open_chat_use_case.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/send_chat_message_use_case.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/watch_chat_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart' show Either;
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

part 'chat_event.dart';
part 'chat_state.dart';

/// The chat of one event (BRQ-09 S1). Maps events to states; each handler
/// calls one use case.
@injectable
class ChatBloc extends Bloc<ChatEvent, ChatBlocState> {
  ChatBloc(
    @factoryParam this.eventId,
    this._open,
    this._older,
    this._send,
    this._watch,
    this._markRead,
  ) : super(const ChatBlocState()) {
    on<ChatStarted>(_onStarted, transformer: restartable());
    on<ChatReturned>(_onReturned, transformer: restartable());
    on<ChatOlderRequested>(_onOlder, transformer: droppable());
    on<ChatSendPressed>(_onSend);
    on<ChatRetryPressed>(_onRetry);
    on<ChatLiveStarted>(_onLiveStarted);
    on<ChatLiveStopped>((event, emit) => unawaited(_stopLive()));
    on<ChatLiveReceived>(_onLiveReceived, transformer: sequential());
    on<ChatNoticeShown>(
      (event, emit) => emit(state.copyWith(clearNotice: true)),
    );
  }

  final String eventId;
  final OpenChatUseCase _open;
  final LoadOlderMessagesUseCase _older;
  final SendChatMessageUseCase _send;
  final WatchChatUseCase _watch;
  final MarkChatReadUseCase _markRead;
  // Cancelled by _stopLive, which close() calls.
  // ignore: cancel_subscriptions
  StreamSubscription<Either<Failure, ChatLiveEvent>>? _live;

  Future<void> _onStarted(
    ChatStarted event,
    Emitter<ChatBlocState> emit,
  ) async {
    // A retry keeps the failure on screen, with Retry loading.
    emit(
      state.status == ChatLoadStatus.failed
          ? state.copyWith(retrying: true)
          : const ChatBlocState(),
    );
    final result = await _open(eventId);
    result.fold(
      (failure) => emit(
        const ChatBlocState().copyWith(
          status: ChatLoadStatus.failed,
          failure: failure,
        ),
      ),
      (snapshot) => emit(
        const ChatBlocState().copyWith(
          status: ChatLoadStatus.ready,
          chat: snapshot.chat,
          messages: snapshot.messages,
          hasMoreOlder: snapshot.hasMoreOlder,
        ),
      ),
    );
  }

  /// Reads the chat again and replaces the history with what the server
  /// shows now, keeping the own unsent messages and what arrived meanwhile. A
  /// failed read keeps the chat unless the person may not see it any more.
  Future<void> _onReturned(
    ChatReturned event,
    Emitter<ChatBlocState> emit,
  ) async {
    if (state.status != ChatLoadStatus.ready) return;
    final before = {for (final message in state.messages) message.messageId};
    final result = await _open(eventId);
    if (emit.isDone || state.status != ChatLoadStatus.ready) return;
    await result.fold(
      (failure) async {
        final reason = failure is ChatFailure ? failure.reason : null;
        if (reason != ChatFailureReason.membersOnly &&
            reason != ChatFailureReason.notFound) {
          return;
        }
        await _stopLive();
        emit(
          state.copyWith(status: ChatLoadStatus.failed, failure: failure),
        );
      },
      (snapshot) {
        emit(
          state.copyWith(
            chat: snapshot.chat,
            hasMoreOlder: snapshot.hasMoreOlder,
            messages: mergeMessages(snapshot.messages, [
              for (final message in state.messages)
                if (!before.contains(message.messageId) ||
                    (message is ChatUserMessage &&
                        message.delivery != ChatDelivery.sent))
                  message,
            ]),
          ),
        );
        return Future<void>.value();
      },
    );
  }

  Future<void> _onLiveStarted(
    ChatLiveStarted event,
    Emitter<ChatBlocState> emit,
  ) async {
    final chat = state.chat;
    if (chat == null || state.status != ChatLoadStatus.ready) return;
    await _stopLive();
    _live = _watch
        .connect(
          WatchChatParams(
            chatId: chat.chatId,
            lastCreatedAt: () => newestStoredAt(state.messages),
          ),
        )
        .listen(
          (live) => live.fold((_) {}, (live) => add(ChatLiveReceived(live))),
        );
  }

  Future<void> _stopLive() async {
    final live = _live;
    _live = null;
    await live?.cancel();
    if (live != null) await _watch.disconnect();
  }

  Future<void> _onLiveReceived(
    ChatLiveReceived received,
    Emitter<ChatBlocState> emit,
  ) async {
    final live = received.event;
    switch (live) {
      case ChatLiveMessage(:final message):
        emit(
          state.copyWith(messages: mergeMessages(state.messages, [message])),
        );
        await _readUpTo(message);
      case ChatLiveCaughtUp(:final messages):
        emit(state.copyWith(messages: mergeMessages(state.messages, messages)));
        if (messages.isNotEmpty) await _readUpTo(messages.last);
      case ChatLiveMessageRemoved(:final messageId, :final hidden):
        emit(state.copyWith(messages: _removed(messageId, hidden: hidden)));
      case ChatLiveStateChanged(:final state, :final readOnlyAt):
        emit(
          this.state.copyWith(
            chat: this.state.chat?.copyWith(
              state: state,
              readOnlyAt: readOnlyAt,
              canWrite: state == ChatState.open,
            ),
          ),
        );
      case ChatLiveMembershipRevoked():
        await _stopLive();
        emit(
          state.copyWith(
            status: ChatLoadStatus.failed,
            failure: const ChatFailure(
              reason: ChatFailureReason.membersOnly,
              source: 'ChatBloc',
            ),
          ),
        );
      case ChatLiveAccountRestricted():
        // The account may not use chats: live updates stop and the screen
        // stays; a send answers the restriction with its end date.
        await _stopLive();
      case ChatLiveConnected() ||
          ChatLiveDisconnected() ||
          ChatLiveUnreadChanged():
        break;
    }
  }

  /// Moves the read marker over a message another member wrote while the
  /// chat is open (BRQ-09 S1 step 1, R8); own messages never count.
  Future<void> _readUpTo(ChatMessage message) async {
    final chat = state.chat;
    if (chat == null) return;
    if (message is ChatUserMessage && message.isOwn) return;
    await _markRead(
      MarkChatReadParams(chatId: chat.chatId, messageId: message.messageId),
    );
  }

  List<ChatMessage> _removed(String messageId, {required bool hidden}) => [
    for (final message in state.messages)
      if (message.messageId != messageId)
        message
      else if (!hidden)
        ChatRemovedMessage(
          messageId: messageId,
          createdAt: message.createdAt,
          isOwn: message is ChatUserMessage && message.isOwn,
        ),
  ];

  @override
  Future<void> close() async {
    await _stopLive();
    return super.close();
  }

  Future<void> _onOlder(
    ChatOlderRequested event,
    Emitter<ChatBlocState> emit,
  ) async {
    final chat = state.chat;
    final oldest = state.messages.firstOrNull;
    if (chat == null || oldest == null || !state.hasMoreOlder) return;
    emit(state.copyWith(loadingOlder: true));
    final result = await _older(
      LoadOlderParams(chatId: chat.chatId, before: oldest.createdAt),
    );
    result.fold(
      (_) => emit(state.copyWith(loadingOlder: false)),
      (page) => emit(
        state.copyWith(
          loadingOlder: false,
          hasMoreOlder: page.hasMore,
          messages: [...page.messages, ...state.messages],
        ),
      ),
    );
  }

  Future<void> _onSend(ChatSendPressed event, Emitter<ChatBlocState> emit) {
    final key = const Uuid().v4();
    return _deliver(key, event.text, emit, addOptimistic: true);
  }

  Future<void> _onRetry(ChatRetryPressed event, Emitter<ChatBlocState> emit) {
    final failed = state.messages
        .whereType<ChatUserMessage>()
        .where((m) => m.clientMessageId == event.clientMessageId)
        .firstOrNull;
    if (failed == null) return Future<void>.value();
    return _deliver(event.clientMessageId, failed.text, emit, resend: true);
  }

  Future<void> _deliver(
    String key,
    String text,
    Emitter<ChatBlocState> emit, {
    bool addOptimistic = false,
    bool resend = false,
  }) async {
    final chat = state.chat;
    if (chat == null) return;
    if (addOptimistic) {
      emit(
        state.copyWith(
          clearNotice: true,
          messages: [
            ...state.messages,
            ChatUserMessage(
              messageId: key,
              createdAt: DateTime.now().toUtc(),
              authorName: '',
              authorIsOrganizer: chat.myRole == ChatMemberRole.organizer,
              isOwn: true,
              text: text.trim(),
              containsLink: false,
              clientMessageId: key,
              delivery: ChatDelivery.sending,
            ),
          ],
        ),
      );
    } else {
      emit(
        state.copyWith(
          messages: _withDelivery(key, ChatDelivery.sending),
          resendingKey: resend ? key : null,
        ),
      );
    }
    final result = await _send(
      SendChatMessageParams(
        chatId: chat.chatId,
        text: text,
        clientMessageId: key,
      ),
    );
    result.fold((failure) => _finish(emit, _afterFailure(key, failure)), (
      outcome,
    ) {
      final stored = outcome.stored;
      final without = _without(key);
      final ChatMessage? sent =
          stored ?? _own(key)?.withDelivery(ChatDelivery.sent);
      _finish(
        emit,
        state.copyWith(
          messages: sent == null ? without : mergeMessages(without, [sent]),
        ),
      );
    });
  }

  /// Emits the end state of a delivery: the Retry button stops loading.
  void _finish(Emitter<ChatBlocState> emit, ChatBlocState next) =>
      emit(next.copyWith(clearResendingKey: true));

  ChatBlocState _afterFailure(String key, Failure failure) {
    if (failure is ChatFailure) {
      switch (failure.reason) {
        case ChatFailureReason.rateLimited:
          return state.copyWith(
            messages: _withDelivery(key, ChatDelivery.failed),
            notice: ChatNotice(
              ChatNoticeKind.rateLimited,
              until: failure.until,
            ),
          );
        case ChatFailureReason.restricted:
          // Without an end date there is no "until <date>" to show (BRQ-09
          // A7 gives no wording for it); the refusal must still be visible.
          final until = failure.until;
          return state.copyWith(
            messages: _without(key),
            restrictedUntil: until,
            notice: until == null
                ? const ChatNotice(ChatNoticeKind.notSent)
                : null,
          );
        case ChatFailureReason.readOnly:
          return state.copyWith(
            messages: _without(key),
            chat: state.chat?.copyWith(
              canWrite: false,
              state: ChatState.readOnly,
            ),
            notice: const ChatNotice(ChatNoticeKind.readOnly),
          );
        case ChatFailureReason.invalidLength:
        case ChatFailureReason.notFound:
        case ChatFailureReason.membersOnly:
          return state.copyWith(
            messages: _without(key),
            notice: const ChatNotice(ChatNoticeKind.notSent),
          );
      }
    }
    return state.copyWith(messages: _withDelivery(key, ChatDelivery.failed));
  }

  List<ChatMessage> _withDelivery(String key, ChatDelivery delivery) => [
    for (final message in state.messages)
      if (message is ChatUserMessage && message.clientMessageId == key)
        message.withDelivery(delivery)
      else
        message,
  ];

  ChatUserMessage? _own(String key) => state.messages
      .whereType<ChatUserMessage>()
      .where((m) => m.clientMessageId == key)
      .firstOrNull;

  List<ChatMessage> _without(String key) => [
    for (final message in state.messages)
      if (!(message is ChatUserMessage && message.clientMessageId == key))
        message,
  ];
}
