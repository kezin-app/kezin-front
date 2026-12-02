import 'package:auto_route/auto_route.dart';
import 'package:client_chats/src/common/config/constants/client_chats_navigation_paths.dart';
import 'package:client_chats/src/features/event_chat/presentation/screens/chat_screen.dart';
import 'package:flutter/widgets.dart';

part 'client_chats_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientChatsRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => clientChatsRoutes;
}

/// Over the whole app, pushed by the `ChatRouteContract` opener of the client
/// app (Story 109.1): the chat of one event.
final List<AutoRoute> clientChatsRoutes = [
  AutoRoute(page: ChatRoute.page, path: ClientChatsNavigationPaths.chat),
];
