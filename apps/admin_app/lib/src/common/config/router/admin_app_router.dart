import 'package:admin_analytics/admin_analytics.dart';
import 'package:admin_app/src/common/config/router/admin_app_navigation_paths.dart';
import 'package:admin_app/src/common/presentation/screens/admin_home_screen.dart';
import 'package:admin_app/src/common/presentation/screens/admin_not_found_screen.dart';
import 'package:admin_app/src/common/presentation/screens/main_navigation_screen.dart';
import 'package:admin_app/src/common/presentation/screens/root_navigation_screen.dart';
import 'package:admin_app/src/common/presentation/screens/splash_screen.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_events/admin_events.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_places/admin_places.dart';
import 'package:admin_users/admin_users.dart';
import 'package:auto_route/auto_route.dart';
import 'package:shared/admin_navigation.dart';

part 'admin_app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AdminAppRouter extends RootStackRouter {
  /// The routes of the sections, one host route for each [AdminSection]
  /// under its path segment. This is the only list of them: the shell's
  /// children and its tabs both come from it, so a new section is added here.
  static final List<AutoRoute> sectionRoutes = [
    ...adminModerationRoutes,
    ...adminComplianceRoutes,
    ...adminAnalyticsRoutes,
    ...adminUsersRoutes,
    ...adminEventsRoutes,
    ...adminPlacesRoutes,
  ];

  /// The tabs of the shell: the home, the sections and, last, "Page not
  /// found" (built only once such an address is open). Each section has its
  /// own router, so the screens opened in it stay open while the user is in
  /// another one.
  static List<PageRouteInfo> get shellTabs => [
    const AdminHomeRoute(),
    for (final route in sectionRoutes) PageRouteInfo(route.name),
    const AdminNotFoundRoute(),
  ];

  /// The section a tab of the shell shows, null on the home and for an
  /// address that matches no section.
  static AdminSection? sectionOfTab(RouteData<dynamic> tab) =>
      AdminSection.fromSegment(tab.path);

  /// The index of the tab of [section].
  static int tabIndexOf(TabsRouter tabs, AdminSection section) =>
      tabs.stack.indexWhere((page) => sectionOfTab(page.routeData) == section);

  /// Opens the absolute [path] of a screen of the shell (`/home/…`) inside
  /// the shell that is already mounted, so only its content changes and the
  /// sidebar stays. The screens are pushed on the stack of their section, so
  /// Back returns to the queue or to the case the user came from, and the
  /// section's tab is shown.
  ///
  /// Pushing the path on this router would push a whole new root page, a
  /// second shell with its own sidebar over the first; navigating it would
  /// replace a screen of the same kind (a case by another case) and keep its
  /// state. Without a mounted shell, or a section that has not been opened
  /// yet (it has no router), the path is navigated.
  Future<void> openInShell(String path) => _showInShell(
    path,
    (stack, screens) => stack.pushAll(screens),
  );

  /// Shows the absolute [path] of a screen of a section's navigation: when
  /// the section already has that screen, the screens over it close and it
  /// comes back as it was left; otherwise it opens on top.
  Future<void> switchInShell(String path) => _showInShell(
    path,
    (stack, screens) => stack.navigate(screens.last),
  );

  Future<void> _showInShell(
    String path,
    Future<void> Function(StackRouter stack, List<PageRouteInfo> screens) show,
  ) {
    final tabs = innerRouterOf<StackRouter>(
      RootNavigationRoute.name,
    )?.innerRouterOf<TabsRouter>(MainNavigationRoute.name);
    final section = _sectionMatch(matcher.match(path));
    final index = tabs == null || section == null
        ? -1
        : tabs.stack.indexWhere(
            (page) =>
                page.routeData.name == section.name &&
                page.routeData.path == section.path,
          );
    final stack = index < 0 ? null : tabs?.stackRouterOfIndex(index);
    final screens = section?.children;
    if (tabs == null || stack == null || screens == null || screens.isEmpty) {
      return navigatePath(path);
    }
    tabs.setActiveIndex(index);
    return show(stack, [...screens.map(PageRouteInfo.fromMatch)]);
  }

  /// The match of the section in [matches] (those of an address), the one
  /// below the shell's own, or null when the address is not in the shell.
  RouteMatch<dynamic>? _sectionMatch(List<RouteMatch<dynamic>>? matches) {
    var level = matches;
    while (level != null && level.isNotEmpty) {
      for (final match in level) {
        if (match.name == MainNavigationRoute.name) {
          return match.children?.firstOrNull;
        }
      }
      level = level
          .expand((match) => match.children ?? const <RouteMatch<dynamic>>[])
          .toList();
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
            ...sectionRoutes,
            AutoRoute(
              page: AdminNotFoundRoute.page,
              path: AdminAppNavigationPaths.notFoundSegment,
            ),
          ],
        ),
      ],
    ),
  ];
}
