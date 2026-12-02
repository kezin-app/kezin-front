import 'dart:async';

import 'package:client_chats/src/features/event_chat/domain/entities/chat_live_event.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_message.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_repository.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_socket_gateway.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class WatchChatParams extends Equatable {
  const WatchChatParams({
    required this.chatId,
    required this.lastCreatedAt,
    this.firstBackoff = const Duration(seconds: 1),
    this.maxBackoff = const Duration(seconds: 30),
  });

  final String chatId;

  /// The newest message the screen shows, read each time the socket
  /// (re)connects, so the catch-up asks only for what was missed.
  final DateTime? Function() lastCreatedAt;
  final Duration firstBackoff;
  final Duration maxBackoff;

  @override
  List<Object?> get props => [chatId, firstBackoff, maxBackoff];
}

/// Keeps an open chat live (BRQ-09 S1 step 3, AC1): connects the socket,
/// loads the messages missed since the last one shown on every connect and
/// reconnects with a growing backoff after a drop.
///
/// The stream ends only when the listener cancels it or the member loses
/// access (revoked, or an account that may not use chats). Duplicates are the
/// bloc's to drop: it compares message ids.
@lazySingleton
class WatchChatUseCase {
  WatchChatUseCase(this._chats, this._socket, this._unread);

  final ChatRepository _chats;
  final ChatSocketGateway _socket;
  final ChatUnreadTracker _unread;

  Stream<ChatLiveEvent> call(WatchChatParams params) async* {
    var backoff = params.firstBackoff;
    while (true) {
      var access = true;
      try {
        await for (final event in _socket.connect(params.chatId)) {
          if (event is ChatLiveConnected) {
            backoff = params.firstBackoff;
            yield event;
            final missed = await _catchUp(params);
            if (missed.isNotEmpty) yield ChatLiveCaughtUp(missed);
            continue;
          }
          if (event is ChatLiveUnreadChanged) {
            _unread.setCount(event.eventId, event.unreadCount);
          }
          yield event;
          if (event is ChatLiveMembershipRevoked) {
            access = false;
            break;
          }
        }
      } on Object {
        // A refused or failed connection is retried below.
      }
      if (!access) return;
      yield const ChatLiveDisconnected();
      await Future<void>.delayed(backoff);
      backoff = backoff * 2 > params.maxBackoff
          ? params.maxBackoff
          : backoff * 2;
    }
  }

  Future<List<ChatMessage>> _catchUp(WatchChatParams params) async {
    final after = params.lastCreatedAt();
    if (after == null) return const [];
    final result = await _chats.listMessages(params.chatId, after: after);
    return result.fold((_) => const [], (page) => page.messages);
  }
}
