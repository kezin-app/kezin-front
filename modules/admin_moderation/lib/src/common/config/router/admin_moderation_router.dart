import 'package:admin_moderation/src/features/queue/presentation/screens/admin_queue_screen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:shared/admin_navigation.dart';

part 'admin_moderation_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AdminModerationRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => adminModerationRoutes;
}

/// The routes of the moderation section, under the path segment of
/// `AdminSection.moderation`. `apps/admin_app` lists them among the shell's
/// children before the `:section` catch-all; the shell's role gate covers
/// them.
final List<AutoRoute> adminModerationRoutes = [
  AutoRoute(
    page: AdminQueueRoute.page,
    path: AdminSection.moderation.segment,
  ),
];
