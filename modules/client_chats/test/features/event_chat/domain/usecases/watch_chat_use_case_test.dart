import 'dart:async';

import 'package:client_chats/src/features/event_chat/domain/entities/chat_history_page.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_live_event.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_repository.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_socket_gateway.dart';
import 'package:client_chats/src/features/event_chat/domain/rules/merge_messages.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/watch_chat_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockChats extends Mock implements ChatRepository {}

class _MockSocket extends Mock implements ChatSocketGateway {}

ChatUserMessage _message(String id, int minute) => ChatUserMessage(
  messageId: id,
  createdAt: DateTime.utc(2026, 12, 2, 10, minute),
  authorName: 'Aida',
  authorIsOrganizer: false,
  isOwn: false,
  text: id,
  containsLink: false,
);

void main() {
  group('WatchChatUseCase', () {
    test('loads what was missed on every connect', () async {
      final chats = _MockChats();
      final socket = _MockSocket();
      final after = DateTime.utc(2026, 12, 2, 10, 5);
      when(() => chats.listMessages('c-1', after: after)).thenAnswer(
        (_) async => Right(
          ChatHistoryPage(messages: [_message('m-9', 7)], hasMore: false),
        ),
      );
      when(() => socket.watch('c-1')).thenAnswer(
        (_) => Stream<ChatLiveEvent>.fromIterable([
          const ChatLiveConnected(),
          ChatLiveMessage(_message('m-1', 5)),
          const ChatLiveDisconnected(),
          const ChatLiveConnected(),
        ]).map(Right.new),
      );
      final watch = WatchChatUseCase(chats, socket, ChatUnreadTracker());

      final events = await watch
          .connect(WatchChatParams(chatId: 'c-1', lastCreatedAt: () => after))
          .map((e) => e.getOrElse(() => throw StateError('left')))
          .toList();

      expect(events.whereType<ChatLiveConnected>(), hasLength(2));
      expect(events.whereType<ChatLiveCaughtUp>(), hasLength(2));
      expect(
        events.whereType<ChatLiveCaughtUp>().first.messages.single.messageId,
        'm-9',
      );
    });

    test('stops when the member loses access', () async {
      final socket = _MockSocket();
      when(() => socket.watch('c-1')).thenAnswer(
        (_) => Stream<ChatLiveEvent>.fromIterable([
          const ChatLiveMembershipRevoked(),
          const ChatLiveConnected(),
        ]).map(Right.new),
      );
      final watch = WatchChatUseCase(_MockChats(), socket, ChatUnreadTracker());

      final events = await watch
          .connect(WatchChatParams(chatId: 'c-1', lastCreatedAt: () => null))
          .map((e) => e.getOrElse(() => throw StateError('left')))
          .toList();

      expect(events, [const ChatLiveMembershipRevoked()]);
    });
  });

  group('mergeMessages', () {
    test('drops duplicates by id and keeps oldest first', () {
      final merged = mergeMessages(
        [_message('a', 1), _message('c', 3)],
        [_message('b', 2), _message('c', 3)],
      );

      expect(merged.map((m) => m.messageId), ['a', 'b', 'c']);
    });
  });
}
