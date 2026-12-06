import 'dart:async';
import 'dart:convert';

import 'package:client_chats/src/features/event_chat/data/datasources/chat_socket_link.dart';
import 'package:client_chats/src/features/event_chat/data/repositories/web_socket_chat_gateway.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_live_event.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLink extends Mock implements ChatSocketLink {}

class _MockRefresher extends Mock {
  Future<bool> call();
}

/// One scripted socket: the test pushes the server's frames; `close` (by the
/// client) or [drop] (by the server) ends it with a close code.
class _Socket {
  _Socket() {
    when(() => link.frames).thenAnswer((_) => frames.stream);
    when(() => link.closeCode).thenAnswer((_) => code);
    when(() => link.send(any())).thenAnswer((call) {
      sent.add(
        jsonDecode(call.positionalArguments.single as String) as DataMap,
      );
    });
    when(link.close).thenAnswer((_) async {
      code ??= 1000;
      await frames.close();
    });
  }

  final link = _MockLink();
  final frames = StreamController<Object?>();
  final sent = <DataMap>[];
  int? code;

  void push(DataMap frame) => frames.add(jsonEncode(frame));

  void ready() => push({'type': 'ready', 'user_id': 'u-1', 'server_time': ''});

  Future<void> drop(int? closeCode) async {
    code = closeCode;
    await frames.close();
  }

  Iterable<DataMap> sentOf(String type) => sent.where((f) => f['type'] == type);

  /// Confirms every subscribe sent so far.
  Future<void> confirmSubscriptions() async {
    await Future<void>.delayed(const Duration(milliseconds: 5));
    for (final frame in sentOf('subscribe')) {
      push({'type': 'subscribed', 'request_id': frame['request_id']});
    }
  }
}

DataMap _message(String id, {bool isOwn = false}) => {
  'kind': 'user',
  'message_id': id,
  'chat_id': 'c-1',
  'author': {'user_id': 'u-1', 'display_name': 'Me'},
  'author_is_organizer': false,
  'is_own': isOwn,
  'text': 'hi',
  'contains_link': false,
  'created_at': '2026-12-05T10:00:00Z',
};

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  late List<_Socket> sockets;
  late _MockRefresher refresher;

  WebSocketChatGateway gateway({
    Duration heartbeat = const Duration(hours: 1),
    Duration backoff = Duration.zero,
    Duration ackTimeout = const Duration(seconds: 5),
  }) => WebSocketChatGateway.withConnector(
    () async {
      final socket = _Socket();
      sockets.add(socket);
      return socket.link;
    },
    refreshSession: refresher.call,
    firstBackoff: backoff,
    maxBackoff: backoff,
    heartbeat: heartbeat,
    ackTimeout: ackTimeout,
  );

  List<ChatLiveEvent> collect(
    StreamEither<ChatLiveEvent> stream, [
    void Function()? done,
  ]) {
    final events = <ChatLiveEvent>[];
    stream.listen(
      (item) => events.add(item.getOrElse(() => throw StateError('left'))),
      onDone: done,
    );
    return events;
  }

  setUp(() {
    sockets = [];
    refresher = _MockRefresher();
    when(() => refresher()).thenAnswer((_) async => true);
  });

  group('WebSocketChatGateway', () {
    test('sends the JSON ping frame on the heartbeat once ready', () async {
      final chats = gateway(heartbeat: const Duration(milliseconds: 10));
      collect(chats.watch('c-1'));
      await _settle();
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(sockets.single.sentOf('ping'), isEmpty);

      sockets.single.ready();
      await Future<void>.delayed(const Duration(milliseconds: 35));

      expect(sockets.single.sentOf('ping').length, greaterThanOrEqualTo(2));
      expect(sockets.single.sentOf('ping').first, {'type': 'ping'});
    });

    test('shares one socket between chats, one subscription each', () async {
      final chats = gateway();
      final first = collect(chats.watch('c-1'));
      final second = collect(chats.watch('c-2'));
      await _settle();
      sockets.single.ready();
      await sockets.single.confirmSubscriptions();
      await _settle();

      expect(sockets, hasLength(1));
      expect(sockets.single.sentOf('subscribe').map((f) => f['chat_id']), [
        'c-1',
        'c-2',
      ]);
      expect(first, const [ChatLiveConnected()]);
      expect(second, const [ChatLiveConnected()]);

      sockets.single.push({
        'type': 'message_created',
        'chat_id': 'c-2',
        'message': _message('m-1'),
      });
      await _settle();
      expect(first, const [ChatLiveConnected()]);
      expect(second.last, isA<ChatLiveMessage>());
    });

    test('a chat watched later subscribes on the open socket and '
        'unsubscribes when it is left', () async {
      final chats = gateway();
      collect(chats.watch('c-1'));
      await _settle();
      sockets.single.ready();
      await sockets.single.confirmSubscriptions();
      await _settle();

      final later = chats.watch('c-2').listen((_) {});
      await _settle();
      expect(sockets, hasLength(1));
      expect(sockets.single.sentOf('subscribe').last['chat_id'], 'c-2');
      await sockets.single.confirmSubscriptions();
      await _settle();

      await later.cancel();
      await _settle();
      expect(sockets.single.sentOf('unsubscribe').single['chat_id'], 'c-2');
      verifyNever(() => sockets.single.link.close());
    });

    test('closes the socket when the last chat is left', () async {
      final chats = gateway();
      final watch = chats.watch('c-1').listen((_) {});
      await _settle();
      sockets.single.ready();
      await _settle();

      await watch.cancel();
      await _settle();

      verify(() => sockets.single.link.close()).called(1);
      expect(sockets, hasLength(1));
    });

    test('4401 refreshes the token and reconnects at once', () async {
      final chats = gateway(backoff: const Duration(hours: 1));
      final events = collect(chats.watch('c-1'));
      await _settle();
      sockets.single.ready();
      await sockets.single.confirmSubscriptions();
      await _settle();

      await sockets.single.drop(4401);
      await _settle();

      verify(() => refresher()).called(1);
      expect(sockets, hasLength(2));
      sockets.last.ready();
      await sockets.last.confirmSubscriptions();
      await _settle();
      expect(events, const [
        ChatLiveConnected(),
        ChatLiveDisconnected(),
        ChatLiveConnected(),
      ]);
    });

    test('a second 4401 before ready waits for the backoff', () async {
      final chats = gateway(backoff: const Duration(hours: 1));
      collect(chats.watch('c-1'));
      await _settle();
      await sockets.single.drop(4401);
      await _settle();
      await sockets.last.drop(4401);
      await _settle();

      verify(() => refresher()).called(1);
      expect(sockets, hasLength(2));
    });

    test('4403 ends every watch as restricted, without reconnecting', () async {
      final chats = gateway();
      var done = 0;
      final first = collect(chats.watch('c-1'), () => done++);
      final second = collect(chats.watch('c-2'), () => done++);
      await _settle();
      sockets.single.ready();
      await sockets.single.confirmSubscriptions();
      await _settle();

      await sockets.single.drop(4403);
      await _settle();

      expect(first.last, const ChatLiveAccountRestricted());
      expect(second.last, const ChatLiveAccountRestricted());
      expect(first, isNot(contains(const ChatLiveMembershipRevoked())));
      expect(done, 2);
      expect(sockets, hasLength(1));
      verifyNever(() => refresher());
    });

    test('reconnects after an idle close or a lost connection', () async {
      final chats = gateway();
      final events = collect(chats.watch('c-1'));
      await _settle();
      await sockets.single.drop(1000);
      await _settle();
      await sockets.last.drop(null);
      await _settle();

      expect(sockets.length, greaterThanOrEqualTo(3));
      expect(events.take(2), const [
        ChatLiveDisconnected(),
        ChatLiveDisconnected(),
      ]);
      verifyNever(() => refresher());
    });

    test('membership_revoked ends only the watch of its chat', () async {
      final chats = gateway();
      var done = false;
      final revoked = collect(chats.watch('c-1'), () => done = true);
      final other = collect(chats.watch('c-2'));
      await _settle();
      sockets.single.ready();
      await sockets.single.confirmSubscriptions();
      await _settle();

      sockets.single.push({'type': 'membership_revoked', 'chat_id': 'c-1'});
      await _settle();

      expect(revoked.last, const ChatLiveMembershipRevoked());
      expect(done, isTrue);
      expect(other, const [ChatLiveConnected()]);
      verifyNever(() => sockets.single.link.close());
    });

    test('unread_changed reaches every watched chat', () async {
      final chats = gateway();
      final first = collect(chats.watch('c-1'));
      final second = collect(chats.watch('c-2'));
      await _settle();
      sockets.single
        ..ready()
        ..push({
          'type': 'unread_changed',
          'chat_id': 'c-9',
          'event_id': 'e-9',
          'unread_count': 3,
        });
      await _settle();

      const unread = ChatLiveUnreadChanged(
        chatId: 'c-9',
        eventId: 'e-9',
        unreadCount: 3,
      );
      expect(first, const [unread]);
      expect(second, const [unread]);
    });

    group('sendMessage', () {
      test('answers null while the socket is not ready', () async {
        final chats = gateway();
        expect(
          await chats.sendMessage('c-1', clientMessageId: 'k-1', text: 'hi'),
          isNull,
        );
      });

      test('drops the own message_created around its ack', () async {
        final chats = gateway();
        final events = collect(chats.watch('c-1'));
        await _settle();
        final socket = sockets.single..ready();
        await sockets.single.confirmSubscriptions();
        await _settle();

        final sending = chats.sendMessage(
          'c-1',
          clientMessageId: 'k-1',
          text: 'hi',
        );
        await _settle();
        final frame = socket.sentOf('send_message').single;
        expect(frame['client_message_id'], 'k-1');
        expect(frame['chat_id'], 'c-1');
        expect(frame['text'], 'hi');

        socket
          ..push({
            'type': 'message_created',
            'chat_id': 'c-1',
            'message': _message('m-1', isOwn: true),
          })
          ..push({
            'type': 'message_ack',
            'request_id': frame['request_id'],
            'client_message_id': 'k-1',
            'message': _message('m-1', isOwn: true),
          })
          ..push({
            'type': 'message_created',
            'chat_id': 'c-1',
            'message': _message('m-1', isOwn: true),
          });
        final stored = await sending;
        await _settle();

        expect(stored?['message_id'], 'm-1');
        expect(events, const [ChatLiveConnected()]);
      });

      test('passes on an own message from another device once the acks '
          'are in', () async {
        final chats = gateway();
        final events = collect(chats.watch('c-1'));
        await _settle();
        final socket = sockets.single..ready();
        await sockets.single.confirmSubscriptions();
        await _settle();

        final sending = chats.sendMessage(
          'c-1',
          clientMessageId: 'k-1',
          text: 'hi',
        );
        await _settle();
        socket.push({
          'type': 'message_created',
          'chat_id': 'c-1',
          'message': _message('m-other', isOwn: true),
        });
        await _settle();
        expect(events, const [ChatLiveConnected()]);

        socket.push({
          'type': 'message_ack',
          'request_id': socket.sentOf('send_message').single['request_id'],
          'client_message_id': 'k-1',
          'message': _message('m-1', isOwn: true),
        });
        await sending;
        await _settle();

        expect(events, hasLength(2));
        expect((events.last as ChatLiveMessage).message.messageId, 'm-other');
      });

      test('throws the error frame of a refused message', () async {
        final chats = gateway();
        collect(chats.watch('c-1'));
        await _settle();
        final socket = sockets.single..ready();
        await _settle();

        final sending = chats.sendMessage(
          'c-1',
          clientMessageId: 'k-1',
          text: 'hi',
        );
        await _settle();
        socket.push({
          'type': 'error',
          'request_id': socket.sentOf('send_message').single['request_id'],
          'message': 'Chat closed',
          'details': {'status_code': 409, 'error_code': 'CHAT_READ_ONLY'},
        });

        await expectLater(
          sending,
          throwsA(isA<ChatSocketErrorFrameException>()),
        );
      });

      test('answers null when the socket drops before the ack', () async {
        final chats = gateway(backoff: const Duration(hours: 1));
        collect(chats.watch('c-1'));
        await _settle();
        final socket = sockets.single..ready();
        await _settle();

        final sending = chats.sendMessage(
          'c-1',
          clientMessageId: 'k-1',
          text: 'hi',
        );
        await _settle();
        await socket.drop(1011);

        expect(await sending, isNull);
      });

      test('answers null when the ack is late', () async {
        final chats = gateway(ackTimeout: const Duration(milliseconds: 10));
        collect(chats.watch('c-1'));
        await _settle();
        sockets.single.ready();
        await _settle();

        expect(
          await chats.sendMessage('c-1', clientMessageId: 'k-1', text: 'hi'),
          isNull,
        );
      });
    });
  });
}
