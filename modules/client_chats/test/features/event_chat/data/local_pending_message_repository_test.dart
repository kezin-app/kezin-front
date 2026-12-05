import 'package:client_chats/src/features/event_chat/data/repositories/local_pending_message_repository.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/pending_chat_message.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockStorage extends Mock implements LocalStorage {}

void main() {
  test('a storage error is a failure', () async {
    final storage = _MockStorage();
    final repository = LocalPendingMessageRepository(storage);
    when(storage.readAll).thenThrow(StateError('x'));
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenThrow(StateError('x'));

    expect((await repository.listFor('c-1')).isLeft(), isTrue);
    expect(
      (await repository.save(
        PendingChatMessage(
          clientMessageId: 'k-1',
          chatId: 'c-1',
          text: 'hi',
          createdAt: DateTime.utc(2026, 12, 5),
        ),
      )).isLeft(),
      isTrue,
    );
  });
}
