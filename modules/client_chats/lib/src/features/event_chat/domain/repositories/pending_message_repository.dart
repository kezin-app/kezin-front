import 'package:client_chats/src/features/event_chat/domain/entities/pending_chat_message.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The messages composed but not stored by the server, kept on the device
/// across restarts (BRQ-09 A4, NFR-08). A storage error is a failure.
abstract interface class PendingMessageRepository {
  FutureEither<List<PendingChatMessage>> listFor(String chatId);

  FutureEither<Unit> save(PendingChatMessage message);

  FutureEither<Unit> remove(String clientMessageId);
}
