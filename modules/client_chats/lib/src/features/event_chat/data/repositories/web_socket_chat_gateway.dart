import 'dart:async';
import 'dart:convert';

import 'package:client_chats/src/features/event_chat/data/datasources/chat_remote_data_source.dart';
import 'package:client_chats/src/features/event_chat/data/datasources/chat_socket_link.dart';
import 'package:client_chats/src/features/event_chat/data/mappers/chat_frame_mapper.dart';
import 'package:client_chats/src/features/event_chat/domain/entities/chat_live_event.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_socket_gateway.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

/// Refreshes the access token; true when the session is still usable.
typedef ChatSessionRefresher = Future<bool> Function();

/// The server answered a client frame with an `error` frame
/// (`ChatSocketErrorFrame`: the same `message` and `details` as the REST
/// error envelope).
class ChatSocketErrorFrameException implements Exception {
  const ChatSocketErrorFrameException(this.frame);

  final DataMap frame;
}

/// The one chat socket of the app (contract `chats_connect_socket`: "One
/// socket per signed-in app instance"), shared by every open chat.
///
/// - Opens when the first chat is watched and closes when the last watcher
///   leaves. After `ready` it subscribes every watched chat; a chat watched
///   later is subscribed on the open socket, and one no longer watched is
///   unsubscribed.
/// - Sends the JSON `ping` frame every [heartbeat] (Decision D-19): the server
///   closes a socket that sent no frame for 90 seconds.
/// - Close codes: 4401 (token expired or session revoked) refreshes the token
///   and reconnects at once; 4403 (the account may not use chats) ends every
///   watch with [ChatLiveAccountRestricted] and does not reconnect; any other
///   close or a failed connect reconnects with a backoff that doubles from
///   [firstBackoff] up to [maxBackoff] and resets once the server said
///   `ready`.
/// - Sends messages over the socket ([sendMessage]) and de-duplicates the
///   caller's own `message_created` against its `message_ack`: the sender
///   gets its message once, from the ack.
@singleton
class WebSocketChatGateway implements ChatSocketGateway {
  WebSocketChatGateway(TokenStorage tokens, ChatRemoteDataSource remote)
    : this.withConnector(
        IoChatSocketConnector(tokens).call,
        // Any protected request refreshes an expired access token on its 401
        // (the API client's auth interceptor), and ends a revoked session.
        refreshSession: () async {
          try {
            await remote.getBadge();
            return true;
          } on Object {
            return false;
          }
        },
      );

  @visibleForTesting
  WebSocketChatGateway.withConnector(
    this._connect, {
    required this._refreshSession,
    this.firstBackoff = const Duration(seconds: 1),
    this.maxBackoff = const Duration(seconds: 30),
    this.heartbeat = const Duration(seconds: 30),
    this.ackTimeout = const Duration(seconds: 10),
  });

  static const closeUnauthorized = 4401;
  static const closeForbidden = 4403;
  static const _ackedMemory = 200;
  static const _uuid = Uuid();

  final ChatSocketConnector _connect;
  final ChatSessionRefresher _refreshSession;
  final Duration firstBackoff;
  final Duration maxBackoff;
  final Duration heartbeat;
  final Duration ackTimeout;

  final _watchers = <_ChatWatcher>[];
  final _subscribed = <String>{};
  final _subscribing = <String, String>{}; // request_id -> chat_id
  final _sends = <String, Completer<DataMap?>>{}; // request_id -> ack
  final _acked = <String>{}; // message ids answered by an ack
  final _held = <DataMap>[]; // own message_created frames while sending
  ChatSocketLink? _link;
  Timer? _heartbeatTimer;
  bool _running = false;
  bool _ready = false;
  bool _gotReady = false;

  @override
  StreamEither<ChatLiveEvent> watch(String chatId) {
    late final _ChatWatcher watcher;
    final controller = StreamController<Either<Failure, ChatLiveEvent>>(
      onListen: () => _add(watcher),
      onCancel: () => _remove(watcher),
    );
    watcher = _ChatWatcher(chatId, controller);
    return controller.stream;
  }

  /// Sends a message over the socket when it is open and `ready`: answers
  /// the stored message (`message_ack.message`). Answers null when the
  /// socket is not open, drops before the ack or the ack takes longer than
  /// [ackTimeout]; the caller then sends over REST with the same
  /// [clientMessageId], which the server stores once. Throws
  /// [ChatSocketErrorFrameException] when the server refuses the message.
  Future<DataMap?> sendMessage(
    String chatId, {
    required String clientMessageId,
    required String text,
  }) async {
    if (!_ready || _link == null) return null;
    final requestId = _uuid.v4();
    final ack = Completer<DataMap?>();
    _sends[requestId] = ack;
    _sendFrame({
      'type': 'send_message',
      'request_id': requestId,
      'chat_id': chatId,
      'client_message_id': clientMessageId,
      'text': text,
    });
    try {
      return await ack.future.timeout(ackTimeout, onTimeout: () => null);
    } finally {
      _sends.remove(requestId);
      if (_sends.isEmpty) _releaseHeld();
    }
  }

  // ---- watchers ----

  void _add(_ChatWatcher watcher) {
    _watchers.add(watcher);
    if (!_running) {
      unawaited(_run());
      return;
    }
    if (!_ready) return;
    if (_subscribed.contains(watcher.chatId)) {
      watcher.emit(const ChatLiveConnected());
    } else {
      _subscribe(watcher.chatId);
    }
  }

  void _remove(_ChatWatcher watcher) {
    if (!_watchers.remove(watcher)) return;
    if (_watchers.isEmpty) {
      unawaited(_link?.close());
      return;
    }
    final chatId = watcher.chatId;
    if (_watchers.any((w) => w.chatId == chatId)) return;
    if (_ready && _subscribed.remove(chatId)) {
      _sendFrame({
        'type': 'unsubscribe',
        'request_id': _uuid.v4(),
        'chat_id': chatId,
      });
    }
  }

  List<_ChatWatcher> _of(String chatId) =>
      _watchers.where((w) => w.chatId == chatId).toList();

  void _broadcast(ChatLiveEvent event) {
    for (final watcher in _watchers.toList()) {
      watcher.emit(event);
    }
  }

  /// Ends the watches of [chatId] with [event].
  void _endChat(String chatId, ChatLiveEvent event) {
    _subscribed.remove(chatId);
    for (final watcher in _of(chatId)) {
      _watchers.remove(watcher);
      watcher.end(event);
    }
    if (_watchers.isEmpty) unawaited(_link?.close());
  }

  // ---- connection ----

  Future<void> _run() async {
    _running = true;
    var backoff = firstBackoff;
    var refreshed = false;
    try {
      while (_watchers.isNotEmpty) {
        final code = await _connectOnce();
        if (_gotReady) {
          backoff = firstBackoff;
          refreshed = false;
        }
        if (_watchers.isEmpty) break;
        if (code == closeForbidden) {
          final ended = _watchers.toList();
          _watchers.clear();
          for (final watcher in ended) {
            watcher.end(const ChatLiveAccountRestricted());
          }
          break;
        }
        _broadcast(const ChatLiveDisconnected());
        // One refresh per expiry: a socket closed with 4401 again before
        // `ready` waits for the backoff, so a refused session does not loop.
        if (code == closeUnauthorized && !refreshed) {
          refreshed = true;
          if (await _refreshSession()) continue;
        }
        await Future<void>.delayed(backoff);
        backoff = backoff * 2 > maxBackoff ? maxBackoff : backoff * 2;
      }
    } finally {
      _running = false;
    }
  }

  /// One connection: answers its close code once it closed, null when it
  /// could not connect or closed without a code.
  Future<int?> _connectOnce() async {
    _gotReady = false;
    final ChatSocketLink link;
    try {
      link = await _connect();
    } on Object {
      return null;
    }
    if (_watchers.isEmpty) {
      await link.close();
      return link.closeCode;
    }
    _link = link;
    try {
      await for (final raw in link.frames) {
        final frame = _decode(raw);
        if (frame != null) _onFrame(frame);
      }
    } on Object {
      // A lost connection; the close code tells the rest.
    } finally {
      _link = null;
      _ready = false;
      _heartbeatTimer?.cancel();
      _heartbeatTimer = null;
      _subscribed.clear();
      _subscribing.clear();
      for (final ack in _sends.values) {
        if (!ack.isCompleted) ack.complete(null);
      }
      _releaseHeld();
    }
    return link.closeCode;
  }

  void _subscribe(String chatId) {
    if (_subscribing.containsValue(chatId)) return;
    final requestId = _uuid.v4();
    _subscribing[requestId] = chatId;
    _sendFrame({
      'type': 'subscribe',
      'request_id': requestId,
      'chat_id': chatId,
    });
  }

  void _sendFrame(DataMap frame) {
    try {
      _link?.send(jsonEncode(frame));
    } on Object {
      // The socket is closing; its end reconnects.
    }
  }

  // ---- frames ----

  void _onFrame(DataMap frame) {
    switch (frame['type']) {
      case 'ready':
        _ready = true;
        _gotReady = true;
        _heartbeatTimer?.cancel();
        _heartbeatTimer = Timer.periodic(
          heartbeat,
          (_) => _sendFrame(const {'type': 'ping'}),
        );
        _watchers.map((w) => w.chatId).toSet().forEach(_subscribe);
      case 'subscribed':
        final chatId = _subscribing.remove(frame['request_id']);
        if (chatId == null) return;
        final watchers = _of(chatId);
        if (watchers.isEmpty) {
          _sendFrame({
            'type': 'unsubscribe',
            'request_id': _uuid.v4(),
            'chat_id': chatId,
          });
          return;
        }
        _subscribed.add(chatId);
        for (final watcher in watchers) {
          watcher.emit(const ChatLiveConnected());
        }
      case 'message_ack':
        _onAck(frame);
      case 'message_created':
        _onCreated(frame);
      case 'error':
        _onError(frame);
      case 'unread_changed':
        final event = ChatFrameMapper.parse(frame);
        if (event != null) _broadcast(event);
      case 'membership_revoked':
        final chatId = frame['chat_id'];
        if (chatId is String) {
          _endChat(chatId, const ChatLiveMembershipRevoked());
        }
      default:
        _route(frame);
    }
  }

  void _onAck(DataMap frame) {
    final message = (frame['message'] as Map?)?.cast<String, Object?>();
    final messageId = message?['message_id'];
    if (messageId is String) {
      _acked.add(messageId);
      if (_acked.length > _ackedMemory) _acked.remove(_acked.first);
      _held.removeWhere((held) => _messageIdOf(held) == messageId);
    }
    final ack = _sends.remove(frame['request_id']);
    if (ack != null && !ack.isCompleted) ack.complete(message);
    if (_sends.isEmpty) _releaseHeld();
  }

  /// The caller's own message reaches this socket twice: as the ack of its
  /// `send_message` and as `message_created`. The created frame of an acked
  /// message is dropped; an own one arriving while a send waits for its ack
  /// is held until the acks are in (it may be the same message).
  void _onCreated(DataMap frame) {
    final messageId = _messageIdOf(frame);
    if (messageId != null && _acked.contains(messageId)) return;
    final message = frame['message'];
    final isOwn = message is Map && message['is_own'] == true;
    if (isOwn && _sends.isNotEmpty) {
      _held.add(frame);
      return;
    }
    _route(frame);
  }

  void _releaseHeld() {
    final held = List.of(_held);
    _held.clear();
    for (final frame in held) {
      final messageId = _messageIdOf(frame);
      if (messageId == null || !_acked.contains(messageId)) _route(frame);
    }
  }

  void _onError(DataMap frame) {
    final requestId = frame['request_id'];
    final ack = _sends.remove(requestId);
    if (ack != null) {
      if (!ack.isCompleted) {
        ack.completeError(ChatSocketErrorFrameException(frame));
      }
      if (_sends.isEmpty) _releaseHeld();
      return;
    }
    final chatId = _subscribing.remove(requestId);
    if (chatId == null) return;
    final details = frame['details'];
    final code = details is Map ? details['error_code'] : null;
    // The member may not read this chat (any more): the same as a
    // revocation. Any other refusal is retried on the next connect.
    if (code == 'CHAT_MEMBERS_ONLY' || code == 'CHAT_NOT_FOUND') {
      _endChat(chatId, const ChatLiveMembershipRevoked());
    }
  }

  /// A chat frame goes to the watchers of its chat.
  void _route(DataMap frame) {
    final chatId = frame['chat_id'];
    if (chatId is! String) return;
    final event = ChatFrameMapper.parse(frame);
    if (event == null) return;
    for (final watcher in _of(chatId)) {
      watcher.emit(event);
    }
  }

  static String? _messageIdOf(DataMap frame) {
    final message = frame['message'];
    final id = message is Map ? message['message_id'] : null;
    return id is String ? id : null;
  }

  static DataMap? _decode(Object? raw) {
    try {
      if (raw is! String) return null;
      final json = jsonDecode(raw);
      return json is DataMap ? json : null;
    } on Object {
      return null;
    }
  }
}

class _ChatWatcher {
  _ChatWatcher(this.chatId, this._controller);

  final String chatId;
  final StreamController<Either<Failure, ChatLiveEvent>> _controller;

  void emit(ChatLiveEvent event) {
    if (!_controller.isClosed) _controller.add(Right(event));
  }

  void end(ChatLiveEvent event) {
    emit(event);
    unawaited(_controller.close());
  }
}
