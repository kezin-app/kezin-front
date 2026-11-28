import 'package:admin_app/src/common/config/router/admin_app_navigation_paths.dart';
import 'package:admin_app/src/common/presentation/screens/admin_home_screen.dart';
import 'package:admin_app/src/common/presentation/screens/admin_section_screen.dart';
import 'package:admin_app/src/common/presentation/screens/main_navigation_screen.dart';
import 'package:admin_app/src/common/presentation/screens/root_navigation_screen.dart';
import 'package:admin_app/src/common/presentation/screens/splash_screen.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

part 'admin_app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AdminAppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(
      page: RootNavigationRoute.page,
      path: AdminAppNavigationPaths.root,
      initial: true,
      children: [
        AutoRoute(
          page: SplashRoute.page,
          path: AdminAppNavigationPaths.splashSegment,
        ),
        ...adminAuthRoutes,
        AutoRoute(
          page: MainNavigationRoute.page,
          path: AdminAppNavigationPaths.homeSegment,
          children: [
            AutoRoute(
              page: AdminHomeRoute.page,
              path: AdminAppNavigationPaths.adminHomeSegment,
              initial: true,
            ),
            // A module that is built registers its routes here, each under
            // the path segment of its AdminSection, before this catch-all
            // that shows "coming soon" for the sections not built yet.
            ...adminModerationRoutes,
            AutoRoute(
              page: AdminSectionRoute.page,
              path: AdminAppNavigationPaths.sectionSegment,
            ),
          ],
        ),
      ],
    ),
  ];
}
