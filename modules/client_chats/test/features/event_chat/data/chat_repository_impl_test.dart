import 'package:client_chats/src/features/event_chat/data/datasources/chat_remote_data_source.dart';
import 'package:client_chats/src/features/event_chat/data/repositories/chat_repository_impl.dart';
import 'package:client_chats/src/features/event_chat/data/repositories/web_socket_chat_gateway.dart';
import 'package:client_chats/src/features/event_chat/domain/failures/chat_failure.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements ChatRemoteDataSource {}

class _MockSocket extends Mock implements WebSocketChatGateway {}

DataMap _message(String id) => {
  'kind': 'user',
  'message_id': id,
  'chat_id': 'c-1',
  'author': {'user_id': 'u-1', 'display_name': 'Me'},
  'author_is_organizer': false,
  'is_own': true,
  'text': 'hi',
  'contains_link': false,
  'created_at': '2026-12-05T10:00:00Z',
};

void main() {
  late _MockRemote remote;
  late _MockSocket socket;
  late ChatRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    socket = _MockSocket();
    repository = ChatRepositoryImpl(remote, socket);
  });

  Future<DataMap?> socketSend() => socket.sendMessage(
    'c-1',
    clientMessageId: 'k-1',
    text: 'hi',
  );

  Future<DataMap> restSend() =>
      remote.sendMessage('c-1', clientMessageId: 'k-1', text: 'hi');

  group('ChatRepositoryImpl.sendMessage', () {
    test('sends over the socket when it answers the ack', () async {
      when(socketSend).thenAnswer((_) async => _message('m-1'));

      final result = await repository.sendMessage(
        'c-1',
        clientMessageId: 'k-1',
        text: 'hi',
      );

      final stored = result.getOrElse(() => throw StateError('left'));
      expect(stored.messageId, 'm-1');
      expect(stored.clientMessageId, 'k-1');
      verifyNever(restSend);
    });

    test('falls back to REST with the same key when the socket cannot '
        'send', () async {
      when(socketSend).thenAnswer((_) async => null);
      when(restSend).thenAnswer((_) async => {'message': _message('m-2')});

      final result = await repository.sendMessage(
        'c-1',
        clientMessageId: 'k-1',
        text: 'hi',
      );

      expect(
        result.getOrElse(() => throw StateError('left')).messageId,
        'm-2',
      );
      verify(restSend).called(1);
    });

    test('maps an error frame like the REST error envelope', () async {
      when(socketSend).thenThrow(
        const ChatSocketErrorFrameException({
          'type': 'error',
          'request_id': 'r-1',
          'message': 'Chat closed',
          'details': {'status_code': 409, 'error_code': 'CHAT_READ_ONLY'},
        }),
      );

      final result = await repository.sendMessage(
        'c-1',
        clientMessageId: 'k-1',
        text: 'hi',
      );

      final failure = result.fold((f) => f, (_) => null);
      expect(failure, isA<ChatFailure>());
      expect(
        failure,
        isA<ChatFailure>().having(
          (f) => f.reason,
          'reason',
          ChatFailureReason.readOnly,
        ),
      );
      verifyNever(restSend);
    });
  });
}
