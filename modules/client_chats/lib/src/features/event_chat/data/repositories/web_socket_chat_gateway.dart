import 'dart:async';
import 'dart:convert';

import 'package:client_chats/src/features/event_chat/data/mappers/chat_frame_mapper.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_live_event.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_socket_gateway.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import 'package:web_socket_channel/io.dart';

/// `GET /v1/chats/ws` over a [IOWebSocketChannel]: the access token goes in
/// the `Authorization` header of the handshake, the app subscribes to the
/// chat once the server said "ready" and pings every 30 seconds (contract
/// `chats_connect_socket`). The URL is the API URL with the `ws` scheme.
@Singleton(as: ChatSocketGateway)
class WebSocketChatGateway implements ChatSocketGateway {
  WebSocketChatGateway(this._tokens);

  static const _heartbeat = Duration(seconds: 30);
  static const _accountClosedCode = 4403;

  final TokenStorage _tokens;

  @override
  Stream<ChatLiveEvent> connect(String chatId) async* {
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
