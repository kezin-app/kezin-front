import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/config/constants/client_events_navigation_paths.dart';
import 'package:client_events/src/features/event_page/presentation/screens/event_page_screen.dart';
import 'package:flutter/widgets.dart';

part 'client_events_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientEventsRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [...clientEventsPublicRoutes];
}

/// Over the whole app, pushed by the `EventRouteContract` opener of the
/// client app (Story 103.2, D5): a guest and a user open the same page.
final List<AutoRoute> clientEventsPublicRoutes = [
  AutoRoute(
    page: EventPageRoute.page,
    path: ClientEventsNavigationPaths.eventPage,
  ),
];
