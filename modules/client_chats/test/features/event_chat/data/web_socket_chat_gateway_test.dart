import 'package:client_chats/src/features/event_chat/data/repositories/web_socket_chat_gateway.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_live_event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WebSocketChatGateway', () {
    WebSocketChatGateway gatewayOf(
      List<Stream<ChatLiveEvent> Function()> attempts,
      List<String> calls,
    ) => WebSocketChatGateway.withAttempt(
      (chatId) {
        calls.add(chatId);
        final index = calls.length - 1;
        return index < attempts.length
            ? attempts[index]()
            : const Stream<ChatLiveEvent>.empty();
      },
      firstBackoff: Duration.zero,
      maxBackoff: Duration.zero,
    );

    test('reconnects after a drop and a refused connection', () async {
      final calls = <String>[];
      final gateway = gatewayOf([
        () => Stream.fromIterable([const ChatLiveConnected()]),
        () => Stream<ChatLiveEvent>.error(StateError('refused')),
        () => Stream.fromIterable([const ChatLiveConnected()]),
      ], calls);

      final events = await gateway
          .watch('c-1')
          .take(5)
          .map((e) => e.getOrElse(() => throw StateError('left')))
          .toList();

      expect(events, const [
        ChatLiveConnected(),
        ChatLiveDisconnected(),
        ChatLiveDisconnected(),
        ChatLiveConnected(),
        ChatLiveDisconnected(),
      ]);
      expect(calls, ['c-1', 'c-1', 'c-1']);
    });

    test('stops when the member loses access', () async {
      final calls = <String>[];
      final gateway = gatewayOf([
        () => Stream.fromIterable([
          const ChatLiveConnected(),
          const ChatLiveMembershipRevoked(),
        ]),
      ], calls);

      final events = await gateway
          .watch('c-1')
          .map((e) => e.getOrElse(() => throw StateError('left')))
          .toList();

      expect(events, const [ChatLiveConnected(), ChatLiveMembershipRevoked()]);
      expect(calls, hasLength(1));
    });
  });
}
