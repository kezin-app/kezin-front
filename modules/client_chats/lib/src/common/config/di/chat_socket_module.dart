import 'package:client_chats/src/features/event_chat/data/repositories/web_socket_chat_gateway.dart';
import 'package:client_chats/src/features/event_chat/domain/repositories/chat_socket_gateway.dart';
import 'package:injectable/injectable.dart';

/// The one chat socket of the app: the domain watches chats through
/// [ChatSocketGateway], the chat repository sends messages over the same
/// [WebSocketChatGateway].
@module
abstract class ChatSocketModule {
  @singleton
  ChatSocketGateway chatSocketGateway(WebSocketChatGateway gateway) => gateway;
}
