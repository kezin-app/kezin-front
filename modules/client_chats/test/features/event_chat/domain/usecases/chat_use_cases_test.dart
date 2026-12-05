import 'package:client_chats/src/features/event_chat/domain/entities/chat_history_page.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_view.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/pending_chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/failures/chat_failure.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_repository.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/pending_message_repository.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/open_chat_use_case.dart';
import 'package:client_chats/src/features/event_chat/domain/usecases/send_chat_message_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockChats extends Mock implements ChatRepository {}

class _MemoryPending implements PendingMessageRepository {
  final Map<String, PendingChatMessage> items = {};

  @override
  FutureEither<List<PendingChatMessage>> listFor(String chatId) async =>
      Right(items.values.where((m) => m.chatId == chatId).toList());

  @override
  FutureEither<Unit> save(PendingChatMessage message) async {
    items[message.clientMessageId] = message;
    return const Right(unit);
  }

  @override
  FutureEither<Unit> remove(String clientMessageId) async {
    items.remove(clientMessageId);
    return const Right(unit);
  }
}

ChatUserMessage _stored(String id, {String? key}) => ChatUserMessage(
  messageId: id,
  createdAt: DateTime.utc(2026, 12, 2, 10),
  authorName: 'Aida',
  authorIsOrganizer: false,
  isOwn: true,
  text: 'Hi',
  containsLink: false,
  clientMessageId: key,
);

const _chat = ChatView(
  chatId: 'c-1',
  eventId: 'e-1',
  eventTitle: 'Board games',
  state: ChatState.open,
  myRole: ChatMemberRole.participant,
  canWrite: true,
  organizerBlocked: false,
  unreadCount: 3,
);

void main() {
  late _MockChats chats;
  late _MemoryPending pending;

  setUp(() {
    chats = _MockChats();
    pending = _MemoryPending();
  });

  group('SendChatMessageUseCase', () {
    SendChatMessageUseCase build() => SendChatMessageUseCase(chats, pending);

    test('keeps the copy while sending and drops it once stored', () async {
      when(() => chats.sendMessage('c-1', clientMessageId: 'k-1', text: 'Hi'))
          .thenAnswer((_) async {
            expect(pending.items, contains('k-1'));
            return Right(_stored('m-1', key: 'k-1'));
          });

      final result = await build()(
        const SendChatMessageParams(
          chatId: 'c-1',
          text: '  Hi ',
          clientMessageId: 'k-1',
        ),
      );

      expect(result.isRight(), isTrue);
      expect(pending.items, isEmpty);
    });

    test('keeps the copy after a failure a retry can fix', () async {
      when(
        () => chats.sendMessage(
          any(),
          clientMessageId: any(named: 'clientMessageId'),
          text: any(named: 'text'),
        ),
      ).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      final result = await build()(
        const SendChatMessageParams(chatId: 'c-1', text: 'Hi'),
      );

      expect(result.isLeft(), isTrue);
      expect(pending.items, hasLength(1));
    });

    test('drops the copy after a refusal no retry fixes', () async {
      when(
        () => chats.sendMessage(
          any(),
          clientMessageId: any(named: 'clientMessageId'),
          text: any(named: 'text'),
        ),
      ).thenAnswer(
        (_) async => const Left(
          ChatFailure(reason: ChatFailureReason.readOnly, source: 'test'),
        ),
      );

      await build()(const SendChatMessageParams(chatId: 'c-1', text: 'Hi'));

      expect(pending.items, isEmpty);
    });

    test('refuses a text over 2 000 characters without any call', () async {
      final result = await build()(
        SendChatMessageParams(chatId: 'c-1', text: 'x' * 2001),
      );

      expect(
        result.swap().getOrElse(() => throw StateError('')),
        isA<ChatFailure>(),
      );
      expect(pending.items, isEmpty);
      verifyNever(
        () => chats.sendMessage(
          any(),
          clientMessageId: any(named: 'clientMessageId'),
          text: any(named: 'text'),
        ),
      );
    });
  });

  group('OpenChatUseCase', () {
    test(
      'loads the chat, moves the marker and appends unsent messages',
      () async {
        when(() => chats.getByEvent('e-1'))
            .thenAnswer((_) async => const Right(_chat));
        when(() => chats.listMessages('c-1')).thenAnswer(
          (_) async =>
              Right(ChatHistoryPage(messages: [_stored('m-1')], hasMore: true)),
        );
        when(() => chats.updateReadMarker('c-1', 'm-1'))
            .thenAnswer((_) async => const Right(0));
        await pending.save(
          PendingChatMessage(
            clientMessageId: 'k-9',
            chatId: 'c-1',
            text: 'Late',
            createdAt: DateTime.utc(2026, 12, 2, 11),
          ),
        );

        final result = await OpenChatUseCase(
          chats,
          pending,
          ChatUnreadTracker(),
        )('e-1');
        final snapshot = result.getOrElse(() => throw StateError(''));

        expect(snapshot.chat.unreadCount, 0);
        expect(snapshot.hasMoreOlder, isTrue);
        expect(snapshot.messages.map((m) => m.messageId), ['m-1', 'k-9']);
        expect(
          (snapshot.messages.last as ChatUserMessage).delivery,
          ChatDelivery.failed,
        );
      },
    );

    test('keeps the chat open when the marker fails', () async {
      when(() => chats.getByEvent('e-1'))
          .thenAnswer((_) async => const Right(_chat));
      when(() => chats.listMessages('c-1')).thenAnswer(
        (_) async =>
            Right(ChatHistoryPage(messages: [_stored('m-1')], hasMore: false)),
      );
      when(() => chats.updateReadMarker('c-1', 'm-1')).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      final result = await OpenChatUseCase(chats, pending, ChatUnreadTracker())(
        'e-1',
      );

      expect(result.getOrElse(() => throw StateError('')).chat.unreadCount, 3);
    });
  });
}
