import 'package:admin_analytics/admin_analytics.dart';
import 'package:admin_app/src/router/admin_app_navigation_paths.dart';
import 'package:admin_app/src/router/admin_screen_origins.dart';
import 'package:admin_app/src/router/duplicate_screen_guard.dart';
import 'package:admin_app/src/session/root_navigation_screen.dart';
import 'package:admin_app/src/session/splash_screen.dart';
import 'package:admin_app/src/shell/admin_home_screen.dart';
import 'package:admin_app/src/shell/admin_not_found_screen.dart';
import 'package:admin_app/src/shell/main_navigation_screen.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_events/admin_events.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_places/admin_places.dart';
import 'package:admin_users/admin_users.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/admin_navigation.dart';

part 'admin_app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AdminAppRouter extends RootStackRouter {
  AdminAppRouter() {
    screenOrigins.onReturn = _showSection;
  }

  /// The sections screens were opened from, for Back. Every navigator of the
  /// router needs one of its observers (see [navigatorObservers]).
  final AdminScreenOrigins screenOrigins = AdminScreenOrigins();

  @override
  late final List<AutoRouteGuard> guards = [const DuplicateScreenGuard()];

  /// Told that the next address takes over the current history entry; the
  /// app points it at its `AdminRouteInformationProvider`.
  VoidCallback onReplaceAddress = () {};

  /// The open forms with input; the app sets it, so navigation inside the
  /// app asks before it loses any (BRQ-13 R16).
  AdminUnsavedChanges? unsavedChanges;

  /// The next address the browser gets replaces the current one.
  void replaceNextAddress() => onReplaceAddress();

  /// The observers each navigator of this router is configured with.
  List<NavigatorObserver> navigatorObservers() => [
    screenOrigins.toObserver(),
  ];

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

  /// The address the router reads for [uri]: an address no route has, at
  /// any depth, becomes the "Page not found" of the shell. Without this the
  /// router cannot resolve it and a fresh load stays blank.
  Future<Uri> knownAddress(Uri uri) {
    final asked = uri.path.isEmpty ? uri.replace(path: '/') : uri;
    final known = matcher.matchUri(asked, includePrefixMatches: true) != null;
    return SynchronousFuture(
      known ? uri : Uri(path: AdminAppNavigationPaths.unknownAddress),
    );
  }

  /// The address the router reads for [uri] while nobody is signed in: the
  /// browser keeps the sections visited before a sign-out in its history, so
  /// an address of the shell becomes sign-in and takes over that entry.
  Uri signedOutAddress(Uri uri) =>
      uri.pathSegments.firstOrNull == AdminAppNavigationPaths.homeSegment
      ? Uri(path: AdminAppNavigationPaths.signIn)
      : uri;

  /// Whether [location] is not a page of its own: the root and the splash,
  /// shown until the session is checked. They are not reported to the
  /// browser, so they make no history entry and a reload meanwhile keeps the
  /// address the app was opened with.
  static bool isTransientAddress(String? location) =>
      location == AdminAppNavigationPaths.root ||
      location == '/${AdminAppNavigationPaths.splashSegment}';

  /// Opens the absolute [path] of a screen of the shell (`/home/…`) inside
  /// the shell that is already mounted, so only its content changes and the
  /// sidebar stays. The screen is pushed on the stack of its section, which
  /// is shown; a section not opened yet gets the screens above it first (the
  /// list under a profile). Back returns to the queue or to the case the user
  /// came from, also when that is in another section.
  ///
  /// Pushing the path on this router would push a whole new root page, a
  /// second shell with its own sidebar over the first; navigating it would
  /// replace a screen of the same kind (a case by another case) and keep its
  /// state. Without a mounted shell the path is navigated.
  Future<void> openInShell(String path) {
    final unsaved = unsavedChanges;
    final target = _shellTargetOf(path);
    // The screen with the input stays in its section; leaving the section is
    // still asked about.
    if (unsaved != null &&
        unsaved.hasVisibleUnsaved &&
        target != null &&
        target.index != target.tabs.activeIndex) {
      return _afterAsking(
        unsaved,
        AdminLeaveKind.switchSection,
        () => _openInShell(path),
      );
    }
    return _openInShell(path);
  }

  Future<void> _afterAsking(
    AdminUnsavedChanges unsaved,
    AdminLeaveKind kind,
    Future<void> Function() go,
  ) async {
    if (await unsaved.confirm(kind)) await go();
  }

  Future<void> _openInShell(String path) {
    final target = _shellTargetOf(path);
    if (target == null) return _navigateInShell(path);
    final (:tabs, :index, :section, :stack, :screens, :screen) = target;

    // A screen that is already on top stays; its Back still leads here.
    final shown = stack != null && DuplicateScreenGuard.isOnTop(stack, screen);
    final depth = switch (stack) {
      null => screens.length - 1,
      _ => stack.stack.length - (shown ? 1 : 0),
    };
    final origin = tabs.current.name;
    if (origin != section.name) {
      screenOrigins.record(section: section.name, depth: depth, origin: origin);
    }

    if (stack == null) return _navigateInShell(path);
    tabs.setActiveIndex(index);
    return shown ? Future.value() : stack.pushAll([screens.last]);
  }

  /// Shows the absolute [path] of a screen of a section's navigation: when
  /// the section already has that screen, the screens over it close and it
  /// comes back as it was left; otherwise it opens on top.
  Future<void> switchInShell(String path) {
    final unsaved = unsavedChanges;
    final target = _shellTargetOf(path);
    if (unsaved != null && target != null) {
      final section = AdminUnsavedChanges.sectionOf(path);
      // The screens over the one asked for close.
      final drops =
          (target.stack?.stack.length ?? 0) > 1 &&
          section != null &&
          unsaved.hasUnsavedIn(section);
      final leaves =
          target.index != target.tabs.activeIndex && unsaved.hasVisibleUnsaved;
      if (drops || leaves) {
        return _afterAsking(
          unsaved,
          drops ? AdminLeaveKind.discard : AdminLeaveKind.switchSection,
          () => _switchInShell(path),
        );
      }
    }
    return _switchInShell(path);
  }

  Future<void> _switchInShell(String path) {
    final target = _shellTargetOf(path);
    final stack = target?.stack;
    if (target == null || stack == null) return _navigateInShell(path);
    target.tabs.setActiveIndex(target.index);
    return stack.navigate(target.screens.last);
  }

  /// Shows [section] again: a screen opened from it was closed with Back.
  void _showSection(String section) {
    final tabs = _shellTabs;
    final index =
        tabs?.stack.indexWhere((page) => page.routeData.name == section) ?? -1;
    if (index >= 0) tabs?.setActiveIndex(index);
  }

  /// Navigates the absolute [path] from this router. `navigatePath` asks the
  /// deepest router first, and the shell's catch-all there would take any
  /// absolute path as an unknown address of its own.
  Future<void> _navigateInShell(String path) =>
      navigateAll(matcher.match(path, includePrefixMatches: true) ?? const []);

  TabsRouter? get _shellTabs => innerRouterOf<StackRouter>(
    RootNavigationRoute.name,
  )?.innerRouterOf<TabsRouter>(MainNavigationRoute.name);

  /// Where [path] opens in the mounted shell: its section's tab, that tab's
  /// stack (null until the section is opened) and the screens of the path,
  /// from the section's first one. Null outside the shell.
  ({
    TabsRouter tabs,
    int index,
    RouteMatch<dynamic> section,
    StackRouter? stack,
    List<PageRouteInfo> screens,
    RouteMatch<dynamic> screen,
  })?
  _shellTargetOf(String path) {
    final tabs = _shellTabs;
    final section = _sectionMatch(
      matcher.match(path, includePrefixMatches: true),
    );
    if (tabs == null || section == null) return null;
    final screens = section.children;
    final index = tabs.stack.indexWhere(
      (page) =>
          page.routeData.name == section.name &&
          page.routeData.path == section.path,
    );
    final screen = screens?.lastOrNull;
    if (index < 0 || screens == null || screen == null) return null;
    return (
      tabs: tabs,
      index: index,
      section: section,
      stack: tabs.stackRouterOfIndex(index),
      screens: [...screens.map(PageRouteInfo.fromMatch)],
      screen: screen,
    );
  }

  /// The match of the section in [matches] (those of an address), the one
  /// below the shell's own, or null when the address is not in the shell.
  RouteMatch<dynamic>? _sectionMatch(List<RouteMatch<dynamic>>? matches) {
    var level = matches;
    while (level != null && level.isNotEmpty) {
      for (final match in level) {
        if (match.name == MainNavigationRoute.name) {
          // With the prefix matches the home comes before the section.
          return match.children?.lastOrNull;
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
