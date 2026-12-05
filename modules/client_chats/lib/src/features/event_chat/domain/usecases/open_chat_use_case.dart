import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_snapshot.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_view.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_repository.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/pending_message_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Opens the chat of an event (BRQ-09 S1 steps 1, 4): the chat, its latest 50
/// messages with the unsent ones of this device at the end, and the read
/// marker moved to the latest message.
///
/// The marker is best effort: a failed move leaves the chat open.
@lazySingleton
class OpenChatUseCase extends UseCase<ChatSnapshot, String> {
  OpenChatUseCase(this._chats, this._pending, this._unread);

  static const pageSize = 50;

  final ChatRepository _chats;
  final PendingMessageRepository _pending;
  final ChatUnreadTracker _unread;

  @override
  FutureEither<ChatSnapshot> call(String eventId) async {
    final chatResult = await _chats.getByEvent(eventId);
    final chatFailure = chatResult.fold<Failure?>((f) => f, (_) => null);
    if (chatFailure != null) return Left(chatFailure);
    final chat = chatResult.getOrElse(() => throw StateError('unreachable'));
    final pageResult = await _chats.listMessages(chat.chatId);
    final pageFailure = pageResult.fold<Failure?>((f) => f, (_) => null);
    if (pageFailure != null) return Left(pageFailure);
    final page = pageResult.getOrElse(() => throw StateError('unreachable'));

    // The count the tab total already holds, then what the marker leaves.
    _unread.setCount(chat.eventId, chat.unreadCount);
    var view = chat;
    final latestStored = page.messages.isEmpty
        ? null
        : page.messages.last.messageId;
    if (latestStored != null) {
      final marker = await _chats.updateReadMarker(chat.chatId, latestStored);
      view = marker.fold(
        (_) => chat,
        (unread) =>
            chat.copyWith(unreadCount: unread, lastReadMessageId: latestStored),
      );
    }

    _unread.setCount(chat.eventId, view.unreadCount);
    // Unsent messages that cannot be read are not shown.
    final unsent = (await _pending.listFor(chat.chatId))
        .getOrElse(() => const []);
    final storedKeys = {
      for (final message in page.messages.whereType<ChatUserMessage>())
        if (message.clientMessageId != null) message.clientMessageId,
    };
    final waiting = [
      for (final pending in unsent)
        if (!storedKeys.contains(pending.clientMessageId))
          ChatUserMessage(
            messageId: pending.clientMessageId,
            createdAt: pending.createdAt,
            authorName: '',
            authorIsOrganizer: chat.myRole == ChatMemberRole.organizer,
            isOwn: true,
            text: pending.text,
            containsLink: false,
            clientMessageId: pending.clientMessageId,
            delivery: ChatDelivery.failed,
          ),
    ];
    return Right(
      ChatSnapshot(
        chat: view,
        messages: [...page.messages, ...waiting],
        hasMoreOlder: page.hasMore,
      ),
    );
  }
}
