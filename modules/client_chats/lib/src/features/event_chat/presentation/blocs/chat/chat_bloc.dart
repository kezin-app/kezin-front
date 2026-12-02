import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_view.dart';
import 'package:client_chats/src/features/event_chat/domain/failures/chat_failure.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/load_older_messages_use_case.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/open_chat_use_case.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/send_chat_message_use_case.dart';
import 'package:core/core.dart';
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
  ) : super(const ChatBlocState()) {
    on<ChatStarted>(_onStarted, transformer: restartable());
    on<ChatOlderRequested>(_onOlder, transformer: droppable());
    on<ChatSendPressed>(_onSend);
    on<ChatRetryPressed>(_onRetry);
    on<ChatNoticeShown>(
      (event, emit) => emit(state.copyWith(clearNotice: true)),
    );
  }

  final String eventId;
  final OpenChatUseCase _open;
  final LoadOlderMessagesUseCase _older;
  final SendChatMessageUseCase _send;

  Future<void> _onStarted(
    ChatStarted event,
    Emitter<ChatBlocState> emit,
  ) async {
    emit(const ChatBlocState());
    final result = await _open(eventId);
    result.fold(
      (failure) => emit(
        state.copyWith(status: ChatLoadStatus.failed, failure: failure),
      ),
      (snapshot) => emit(
        state.copyWith(
          status: ChatLoadStatus.ready,
          chat: snapshot.chat,
          messages: snapshot.messages,
          hasMoreOlder: snapshot.hasMoreOlder,
        ),
      ),
    );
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
    return _deliver(event.clientMessageId, failed.text, emit);
  }

  Future<void> _deliver(
    String key,
    String text,
    Emitter<ChatBlocState> emit, {
    bool addOptimistic = false,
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
      emit(state.copyWith(messages: _withDelivery(key, ChatDelivery.sending)));
    }
    final result = await _send(
      SendChatMessageParams(
        chatId: chat.chatId,
        text: text,
        clientMessageId: key,
      ),
    );
    result.fold(
      (failure) => emit(_afterFailure(key, failure)),
      (outcome) => emit(
        state.copyWith(
          messages: [
            for (final message in state.messages)
              if (message is ChatUserMessage && message.clientMessageId == key)
                outcome.stored ?? message.withDelivery(ChatDelivery.sent)
              else
                message,
          ],
        ),
      ),
    );
  }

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
          return state.copyWith(
            messages: _without(key),
            restrictedUntil: failure.until,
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

  List<ChatMessage> _without(String key) => [
    for (final message in state.messages)
      if (!(message is ChatUserMessage && message.clientMessageId == key))
        message,
  ];
}
