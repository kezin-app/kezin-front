import 'package:auto_route/auto_route.dart';

const _home = EmptyShellRoute('AdminTestHomeRoute');

/// A router with the real routes of one or more admin sections under
/// `/home`, as the shell of `apps/admin_app` mounts them, without the shell
/// itself. The shell's own behaviour (sidebar, the role gate of a section)
/// is tested in `apps/admin_app`.
class AdminTestRouter extends RootStackRouter {
  AdminTestRouter(this.sectionRoutes, {this.mountedAt = '/home'});

  /// For example `adminUsersRoutes`.
  final List<AutoRoute> sectionRoutes;

  /// Where the routes are mounted: `/home` for a section of the shell, `/`
  /// for the routes beside it (sign-in).
  final String mountedAt;

  /// The paths a screen asked the shell to open (`context.openAdminPath`),
  /// oldest first; each is also navigated.
  final List<String> openedPaths = [];

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: _home.page, path: mountedAt, children: sectionRoutes),
  ];
}
