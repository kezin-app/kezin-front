import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';

/// Which root screens a staff session state shows, and what happens to the
/// address the app was opened with.
///
/// Call [update] once for every state of the session, in order. The opened
/// address is used up on the way:
///
/// - an address of the auth area (the password setup link) opens instead of
///   the bare sign-in screen. Once shown, it is dropped by a sign-in or a
///   re-check, so a used setup link never comes back;
/// - an address of the shell (a section) opens with the shell. It is dropped
///   when nobody is signed in and no shell is kept.
///
/// The address keeps its route instance from one state to the next, so the
/// declarative router keeps the navigation inside it.
class AdminRootRoutes {
  /// [openedWith] are the routes the app was opened with, if any.
  AdminRootRoutes([Iterable<PageRouteInfo> openedWith = const []])
    : _authAddress = _firstNamed(AdminAuthWrapperRoute.name, openedWith),
      _shellAddress = _firstNamed(MainNavigationRoute.name, openedWith);

  PageRouteInfo? _authAddress;
  PageRouteInfo? _shellAddress;
  bool _authAddressShown = false;

  /// Applies [state] and returns the root routes it shows.
  List<PageRouteInfo> update(StaffSessionState state) {
    if (state.staff != null) {
      _authAddress = null;
      return [_shell];
    }

    final checked = state.status.isSuccess;
    if (!checked && _authAddressShown) _authAddress = null;

    // The server ended the session (idle or revoked): the shell stays under
    // the sign-in screen, so signing in again returns to the same screen with
    // its unsaved input (BRQ-13 A16, NFR-08).
    if (state.keepsShell) return [_shell, const AdminAuthWrapperRoute()];

    // Nobody is known to be signed out yet, so sign-in is not offered.
    if (!checked) return const [SplashRoute()];

    _shellAddress = null;
    _authAddressShown = _authAddress != null;
    return [_authAddress ?? const AdminAuthWrapperRoute()];
  }

  PageRouteInfo get _shell => _shellAddress ?? const MainNavigationRoute();

  static PageRouteInfo? _firstNamed(
    String name,
    Iterable<PageRouteInfo> routes,
  ) => routes.where((route) => route.routeName == name).firstOrNull;
}
