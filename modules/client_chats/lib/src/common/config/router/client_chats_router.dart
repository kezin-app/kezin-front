import 'package:auto_route/auto_route.dart';
import 'package:client_chats/src/features/event_chat/presentation/screens/chat_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

part 'client_chats_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientChatsRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => clientChatsRoutes;
}

/// Over the whole app, opened by path (`ClientChatsPaths`; Story 109.1): the
/// chat of one event.
final List<AutoRoute> clientChatsRoutes = [
  AutoRoute(page: ChatRoute.page, path: ClientChatsPaths.chat),
];
