import 'dart:async';

import 'package:core/core.dart';
import 'package:web_socket_channel/io.dart';

/// One open `GET /v1/chats/ws` socket (contract `chats_connect_socket`): its
/// JSON text frames, a way to send one, and the close code once it closed.
abstract interface class ChatSocketLink {
  /// The frames the server sends; done when the socket closes.
  Stream<Object?> get frames;

  /// The close code the server (or the client) closed the socket with; null
  /// while it is open or when the connection was lost without a close frame.
  int? get closeCode;

  /// Sends one text frame.
  void send(String text);

  Future<void> close();
}

/// Opens a new [ChatSocketLink]; throws when the handshake fails.
typedef ChatSocketConnector = Future<ChatSocketLink> Function();

/// Opens the socket with [IOWebSocketChannel]: the access token goes in the
/// `Authorization` header of the handshake. There is no protocol-level ping:
/// the server only counts JSON frames, so the heartbeat is the JSON `ping`
/// frame the gateway sends. The URL is the API URL with the `ws` scheme.
class IoChatSocketConnector {
  IoChatSocketConnector(this._tokens);

  final TokenStorage _tokens;

  Future<ChatSocketLink> call() async {
    final token = await _tokens.getAccessToken();
    final channel = IOWebSocketChannel.connect(
      _uri(),
      headers: {if (token != null) 'Authorization': 'Bearer $token'},
    );
    await channel.ready;
    return _ChannelLink(channel);
  }

  Uri _uri() {
    final base = Uri.parse(Env.api.url);
    return base.replace(
      scheme: base.scheme == 'http' ? 'ws' : 'wss',
      path: '${base.path.replaceAll(RegExp(r'/$'), '')}/v1/chats/ws',
    );
  }
}

class _ChannelLink implements ChatSocketLink {
  _ChannelLink(this._channel);

  final IOWebSocketChannel _channel;

  @override
  Stream<Object?> get frames => _channel.stream;

  @override
  int? get closeCode => _channel.closeCode;

  @override
  void send(String text) => _channel.sink.add(text);

  @override
  Future<void> close() => _channel.sink.close();
}
