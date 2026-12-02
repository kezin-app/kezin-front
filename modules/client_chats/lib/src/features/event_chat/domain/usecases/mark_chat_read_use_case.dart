import 'package:client_chats/src/features/event_chat/domain/repositories/chat_repository.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class MarkChatReadParams extends Equatable {
  const MarkChatReadParams({required this.chatId, required this.messageId});

  final String chatId;
  final String messageId;

  @override
  List<Object?> get props => [chatId, messageId];
}

/// Moves the read marker to the latest message shown (BRQ-09 S1 step 1, R8).
/// Returns the chat's new unread count.
@lazySingleton
class MarkChatReadUseCase extends UseCase<int, MarkChatReadParams> {
  MarkChatReadUseCase(this._chats);

  final ChatRepository _chats;

  @override
  FutureEither<int> call(MarkChatReadParams params) =>
      _chats.updateReadMarker(params.chatId, params.messageId);
}
