import 'package:client_chats/src/features/event_chat/domain/entities/chat_live_event.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_repository.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_socket_gateway.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class WatchChatParams extends Equatable {
  const WatchChatParams({required this.chatId, required this.lastCreatedAt});

  final String chatId;

  /// The newest message the screen shows, read each time the socket
  /// (re)connects, so the catch-up asks only for what was missed.
  final DateTime? Function() lastCreatedAt;

  @override
  List<Object?> get props => [chatId];
}

/// Keeps an open chat live (BRQ-09 S1 step 3, AC1): watches the socket
/// (which reconnects by itself) and loads the messages missed since the last
/// one shown on every connect.
///
/// The stream ends only when the listener cancels it or the member loses
/// access (revoked, or an account that may not use chats). Duplicates are the
/// bloc's to drop: it compares message ids.
@lazySingleton
class WatchChatUseCase
    implements StreamUseCase<ChatLiveEvent, WatchChatParams> {
  WatchChatUseCase(this._chats, this._socket, this._unread);

  final ChatRepository _chats;
  final ChatSocketGateway _socket;
  final ChatUnreadTracker _unread;

  @override
  StreamEither<ChatLiveEvent> connect(WatchChatParams params) async* {
    await for (final item in _socket.watch(params.chatId)) {
      final event = item.fold<ChatLiveEvent?>((_) => null, (event) => event);
      if (event is ChatLiveUnreadChanged) {
        _unread.setCount(event.eventId, event.unreadCount);
      }
      yield item;
      if (event is ChatLiveConnected) {
        final missed = await _catchUp(params);
        if (missed.isNotEmpty) yield Right(ChatLiveCaughtUp(missed));
      }
      if (event is ChatLiveMembershipRevoked ||
          event is ChatLiveAccountRestricted) {
        return;
      }
    }
  }

  // The listener's cancel releases the socket.
  @override
  Future<void> disconnect() async {}

  Future<List<ChatMessage>> _catchUp(WatchChatParams params) async {
    final after = params.lastCreatedAt();
    if (after == null) return const [];
    final result = await _chats.listMessages(params.chatId, after: after);
    return result.fold((_) => const [], (page) => page.messages);
  }
}
