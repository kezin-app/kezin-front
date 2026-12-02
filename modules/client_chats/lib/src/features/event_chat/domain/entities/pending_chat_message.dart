import 'package:equatable/equatable.dart';

/// A message composed on the device and not yet stored by the server (BRQ-09
/// A4, NFR-08). The [clientMessageId] is the `Idempotency-Key` of every
/// attempt, so a retry never duplicates it.
class PendingChatMessage extends Equatable {
  const PendingChatMessage({
    required this.clientMessageId,
    required this.chatId,
    required this.text,
    required this.createdAt,
  });

  final String clientMessageId;
  final String chatId;
  final String text;
  final DateTime createdAt;

  @override
  List<Object?> get props => [clientMessageId, chatId, text, createdAt];
}
