import 'package:client_chats/src/features/event_chat/data/datasources/chat_remote_data_source.dart';
import 'package:client_chats/src/features/event_chat/data/mappers/chat_failure_mapper.dart';
import 'package:client_chats/src/features/event_chat/data/mappers/chat_mapper.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_history_page.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_view.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: ChatRepository)
class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._remote);

  final ChatRemoteDataSource _remote;

  @override
  FutureEither<ChatView> getByEvent(String eventId) => _call(
    'getByEvent',
    () async => ChatMapper.view(await _remote.getByEvent(eventId)),
  );

  @override
  FutureEither<ChatHistoryPage> listMessages(
    String chatId, {
    int limit = 50,
    DateTime? before,
    DateTime? after,
  }) => _call(
    'listMessages',
    () async => ChatMapper.page(
      await _remote.listMessages(
        chatId,
        limit: limit,
        before: before,
        after: after,
      ),
      newestFirst: after == null,
    ),
  );

  @override
  FutureEither<ChatUserMessage> sendMessage(
    String chatId, {
    required String clientMessageId,
    required String text,
  }) => _call('sendMessage', () async {
    final json = await _remote.sendMessage(
      chatId,
      clientMessageId: clientMessageId,
      text: text,
    );
    final stored = ChatMapper.userMessage(
      (json['message'] as Map).cast<String, Object?>(),
    );
    if (stored == null) throw const FormatException('message');
    return ChatUserMessage(
      messageId: stored.messageId,
      createdAt: stored.createdAt,
      authorName: stored.authorName,
      authorId: stored.authorId,
      authorIsOrganizer: stored.authorIsOrganizer,
      isOwn: true,
      text: stored.text,
      containsLink: stored.containsLink,
      clientMessageId: clientMessageId,
    );
  });

  @override
  FutureEither<int> updateReadMarker(String chatId, String lastReadMessageId) =>
      _call(
        'updateReadMarker',
        () async =>
            (await _remote.updateReadMarker(
                  chatId,
                  lastReadMessageId,
                ))['unread_count']
                as int? ??
            0,
      );

  @override
  FutureEither<int> getUnreadTotal() => _call(
    'getUnreadTotal',
    () async => (await _remote.getBadge())['unread_chat_messages'] as int? ?? 0,
  );

  Future<Either<Failure, T>> _call<T>(
    String operation,
    Future<T> Function() request,
  ) async {
    try {
      return Right(await request());
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(
          source: '$runtimeType.$operation',
        );
        return Left(failure.toChatFailure());
      }
      return Left(UnknownFailure(source: '$runtimeType.$operation'));
    }
  }
}
