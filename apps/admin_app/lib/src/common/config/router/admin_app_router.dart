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
  /// Opens the absolute [path] of a screen of the shell (`/home/…`) inside
  /// the shell that is already mounted, so only its content changes and the
  /// sidebar stays. The screens are pushed on the shell's own stack, so Back
  /// returns to the queue or to the case the user came from.
  ///
  /// Pushing the path on this router would push a whole new root page, a
  /// second shell with its own sidebar over the first; navigating it would
  /// replace a screen of the same kind (a case by another case) and keep its
  /// state.
  /// Without a mounted shell (nothing signed in yet) the path is navigated.
  Future<void> openInShell(String path) {
    final shell = innerRouterOf<StackRouter>(
      RootNavigationRoute.name,
    )?.innerRouterOf<StackRouter>(MainNavigationRoute.name);
    final screens = _shellMatches(matcher.match(path));
    if (shell == null || screens == null || screens.isEmpty) {
      return navigatePath(path);
    }
    return shell.pushAll([...screens.map(PageRouteInfo.fromMatch)]);
  }

  /// The matches below the shell's own in [matches] (those of an address),
  /// or null when the address is not a screen of the shell.
  List<RouteMatch<dynamic>>? _shellMatches(List<RouteMatch<dynamic>>? matches) {
    var level = matches;
    while (level != null) {
      for (final match in level) {
        if (match.name == MainNavigationRoute.name) return match.children;
      }
      level = level
          .expand((match) => match.children ?? const <RouteMatch<dynamic>>[])
          .toList();
      if (level.isEmpty) return null;
    }
    return null;
  }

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
