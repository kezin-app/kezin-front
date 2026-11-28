import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';

/// The root routes for [state]. A confirmed empty session opens the auth
/// area; [authDeepLink] is the auth-area route the app was opened with (for
/// example the password setup link) and is shown instead of the bare
/// sign-in route. Pass the same instance on every call so the declarative
/// router keeps the auth area's own navigation.
///
/// When the server ended the session (idle or revoked), the shell stays in
/// the stack under the sign-in screen, so signing in again returns to the
/// same screen with its unsaved input (BRQ-13 A16, NFR-08).
List<PageRouteInfo<dynamic>> adminRoutesForSessionState(
  StaffSessionState state, {
  PageRouteInfo<dynamic>? authDeepLink,
}) {
  if (state.staff != null) return const [MainNavigationRoute()];

  if (state.keepsShell) {
    return const [MainNavigationRoute(), AdminAuthWrapperRoute()];
  }

  if (state.status.isInitial ||
      state.status.isLoading ||
      state.status.isError) {
    return const [SplashRoute()];
  }

  return [authDeepLink ?? const AdminAuthWrapperRoute()];
}

/// The auth-area route among the routes the app was opened with, if any.
PageRouteInfo<dynamic>? adminAuthDeepLink(
  List<PageRouteInfo<dynamic>>? routes,
) {
  for (final route in routes ?? const <PageRouteInfo<dynamic>>[]) {
    if (route.routeName == AdminAuthWrapperRoute.name) return route;
  }
  return null;
}
