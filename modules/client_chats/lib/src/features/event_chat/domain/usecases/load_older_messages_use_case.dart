import 'package:client_chats/src/features/event_chat/domain/entities/chat_history_page.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_repository.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class LoadOlderParams extends Equatable {
  const LoadOlderParams({required this.chatId, required this.before});

  final String chatId;

  /// `created_at` of the oldest message loaded.
  final DateTime before;

  @override
  List<Object?> get props => [chatId, before];
}

/// Loads the page of 50 messages before the oldest one shown (BRQ-09 S1
/// step 4).
@lazySingleton
class LoadOlderMessagesUseCase
    extends UseCase<ChatHistoryPage, LoadOlderParams> {
  LoadOlderMessagesUseCase(this._chats);

  final ChatRepository _chats;

  @override
  FutureEither<ChatHistoryPage> call(LoadOlderParams params) =>
      _chats.listMessages(
        params.chatId,
        before: params.before,
      );
}
