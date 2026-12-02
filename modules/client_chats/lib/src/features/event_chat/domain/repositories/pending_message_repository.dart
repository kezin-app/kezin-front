import 'package:client_chats/src/features/event_chat/domain/entities/pending_chat_message.dart';

/// The messages composed but not stored by the server, kept on the device
/// across restarts (BRQ-09 A4, NFR-08).
abstract interface class PendingMessageRepository {
  Future<List<PendingChatMessage>> listFor(String chatId);

  Future<void> save(PendingChatMessage message);

  Future<void> remove(String clientMessageId);
}
