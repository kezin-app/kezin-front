import 'dart:convert';

import 'package:client_chats/src/features/event_chat/domain/entities/pending_chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/pending_message_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The unsent messages on the device's [LocalStorage], one key per message,
/// so they survive a restart (BRQ-09 A4, NFR-08). An unreadable value reads
/// as no message.
@Singleton(as: PendingMessageRepository)
class LocalPendingMessageRepository implements PendingMessageRepository {
  LocalPendingMessageRepository(this._storage);

  static const keyPrefix = 'chat_pending_';

  final LocalStorage _storage;

  @override
  FutureEither<List<PendingChatMessage>> listFor(String chatId) =>
      _guard('listFor', () => _listFor(chatId));

  @override
  FutureEither<Unit> save(PendingChatMessage message) =>
      _guard('save', () async {
        await _storage.write(
          key: '$keyPrefix${message.clientMessageId}',
          value: jsonEncode({
            'client_message_id': message.clientMessageId,
            'chat_id': message.chatId,
            'text': message.text,
            'created_at': message.createdAt.toUtc().toIso8601String(),
          }),
        );
        return unit;
      });

  @override
  FutureEither<Unit> remove(String clientMessageId) =>
      _guard('remove', () async {
        await _storage.delete(key: '$keyPrefix$clientMessageId');
        return unit;
      });

  FutureEither<T> _guard<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.$operation'));
    }
  }

  Future<List<PendingChatMessage>> _listFor(String chatId) async {
    final all = await _storage.readAll();
    final messages = <PendingChatMessage>[];
    for (final entry in all.entries) {
      if (!entry.key.startsWith(keyPrefix)) continue;
      final message = _decode(entry.value);
      if (message != null && message.chatId == chatId) messages.add(message);
    }
    messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return messages;
  }

  PendingChatMessage? _decode(String raw) {
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, Object?>) return null;
      final id = json['client_message_id'];
      final chatId = json['chat_id'];
      final text = json['text'];
      final createdAt = json['created_at'];
      if (id is! String ||
          chatId is! String ||
          text is! String ||
          createdAt is! String) {
        return null;
      }
      return PendingChatMessage(
        clientMessageId: id,
        chatId: chatId,
        text: text,
        createdAt: DateTime.parse(createdAt),
      );
    } on Object {
      return null;
    }
  }
}
