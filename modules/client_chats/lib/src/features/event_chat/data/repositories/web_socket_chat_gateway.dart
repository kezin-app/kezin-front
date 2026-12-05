import 'dart:async';
import 'dart:convert';

import 'package:client_chats/src/features/event_chat/data/mappers/chat_frame_mapper.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_live_event.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_socket_gateway.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import 'package:web_socket_channel/io.dart';

/// One connection attempt to a chat; see [_WebSocketAttempt].
typedef ChatSocketAttempt = Stream<ChatLiveEvent> Function(String chatId);

/// Keeps the chat socket open: reconnects after a drop with a backoff that
/// doubles from [firstBackoff] up to [maxBackoff] and resets once connected.
@Singleton(as: ChatSocketGateway)
class WebSocketChatGateway implements ChatSocketGateway {
  WebSocketChatGateway(TokenStorage tokens)
    : this.withAttempt(_WebSocketAttempt(tokens).call);

  @visibleForTesting
  WebSocketChatGateway.withAttempt(
    this._attempt, {
    this.firstBackoff = const Duration(seconds: 1),
    this.maxBackoff = const Duration(seconds: 30),
  });

  final ChatSocketAttempt _attempt;
  final Duration firstBackoff;
  final Duration maxBackoff;

  @override
  StreamEither<ChatLiveEvent> watch(String chatId) async* {
    var backoff = firstBackoff;
    while (true) {
      var revoked = false;
      try {
        await for (final event in _attempt(chatId)) {
          if (event is ChatLiveConnected) backoff = firstBackoff;
          yield Right(event);
          if (event is ChatLiveMembershipRevoked) {
            revoked = true;
            break;
          }
        }
      } on Object {
        // A refused or failed connection is retried below.
      }
      if (revoked) return;
      yield const Right(ChatLiveDisconnected());
      await Future<void>.delayed(backoff);
      backoff = backoff * 2 > maxBackoff ? maxBackoff : backoff * 2;
    }
  }
}

/// `GET /v1/chats/ws` over a [IOWebSocketChannel]: the access token goes in
/// the `Authorization` header of the handshake, the app subscribes to the
/// chat once the server said "ready" and pings every 30 seconds (contract
/// `chats_connect_socket`). The URL is the API URL with the `ws` scheme.
class _WebSocketAttempt {
  _WebSocketAttempt(this._tokens);

  static const _heartbeat = Duration(seconds: 30);
  static const _accountClosedCode = 4403;

  final TokenStorage _tokens;

  /// One connection: completes when the socket closes, errors when it
  /// cannot connect.
  Stream<ChatLiveEvent> call(String chatId) async* {
    final token = await _tokens.getAccessToken();
    final channel = IOWebSocketChannel.connect(
      _uri(),
      headers: {if (token != null) 'Authorization': 'Bearer $token'},
      pingInterval: _heartbeat,
    );
    try {
      await for (final raw in channel.stream) {
        final frame = _decode(raw);
        if (frame == null) continue;
        if (frame['type'] == 'ready') {
          channel.sink.add(
            jsonEncode({
              'type': 'subscribe',
              'request_id': const Uuid().v4(),
              'chat_id': chatId,
            }),
          );
          continue;
        }
        final event = ChatFrameMapper.parse(frame);
        if (event != null) yield event;
      }
      if (channel.closeCode == _accountClosedCode) {
        yield const ChatLiveMembershipRevoked();
      }
    } finally {
      unawaited(channel.sink.close());
    }
  }

  Uri _uri() {
    final base = Uri.parse(Env.api.url);
    return base.replace(
      scheme: base.scheme == 'http' ? 'ws' : 'wss',
      path: '${base.path.replaceAll(RegExp(r'/$'), '')}/v1/chats/ws',
    );
  }

  DataMap? _decode(Object? raw) {
    try {
      if (raw is! String) return null;
      final json = jsonDecode(raw);
      return json is DataMap ? json : null;
    } on Object {
      return null;
    }
  }
}
