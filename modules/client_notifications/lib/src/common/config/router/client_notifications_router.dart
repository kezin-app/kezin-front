import 'package:auto_route/auto_route.dart';
import 'package:client_notifications/src/common/config/constants/client_notifications_navigation_paths.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/screens/notification_settings_screen.dart';

part 'client_notifications_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientNotificationsRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => clientNotificationsRoutes;
}

/// Over the whole app, pushed by the `NotificationSettingsRouteContract`
/// opener of the client app (Story 110.4).
final List<AutoRoute> clientNotificationsRoutes = [
  AutoRoute(
    page: NotificationSettingsRoute.page,
    path: ClientNotificationsNavigationPaths.settings,
  ),
];
