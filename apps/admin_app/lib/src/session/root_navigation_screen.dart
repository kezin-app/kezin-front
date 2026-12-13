import 'package:admin_app/src/router/admin_app_router.dart';
import 'package:admin_app/src/session/admin_root_routes.dart';
import 'package:admin_app/src/session/session_error_page.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The root of the admin content. It starts the session check when it is
/// first built; the desktop gate builds it only once the window has been
/// wide, so a narrow window never sends the request.
///
/// [AdminRootRoutes] decides what each session state shows.
@RoutePage()
class RootNavigationScreen extends StatefulWidget {
  const RootNavigationScreen({super.key});

  @override
  State<RootNavigationScreen> createState() => _RootNavigationScreenState();
}

class _RootNavigationScreenState extends State<RootNavigationScreen> {
  // The declarative router below never reads the routes the app was
  // opened with; they wait here as this route's pending children.
  late final AdminRootRoutes _rootRoutes = AdminRootRoutes([
    for (final match in context.routeData.pendingChildren)
      match.toPageRouteInfo(),
  ]);

  /// The routes of the last session state; empty only until the first one
  /// is read.
  List<PageRouteInfo> _routes = const [];

  @override
  void initState() {
    super.initState();
    context.read<StaffSessionBloc>().add(
      const StaffSessionEvent.checkRequested(),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_routes.isNotEmpty) return;
    final state = context.read<StaffSessionBloc>().state;
    _shellUserId = state.shellUserId;
    _routes = _rootRoutes.update(state);
  }

  /// The shell's owner of the last session state.
  String? _shellUserId;

  void _onSessionChanged(BuildContext context, StaffSessionState state) {
    final previousOwner = _shellUserId;
    _shellUserId = state.shellUserId;
    final routes = _rootRoutes.update(state);
    final newOwner =
        previousOwner != null &&
        _shellUserId != null &&
        previousOwner != _shellUserId;
    // Splash, sign-in and the shell take over each other's history entry, so
    // browser Back never leads to the one that was left.
    if (newOwner || !_sameRoutes(routes, _routes)) {
      (context.router.root as AdminAppRouter).replaceNextAddress();
    }
    setState(() => _routes = routes);
  }

  bool _sameRoutes(List<PageRouteInfo> a, List<PageRouteInfo> b) => listEquals(
    [for (final route in a) route.routeName],
    [for (final route in b) route.routeName],
  );

  @override
  Widget build(BuildContext context) =>
      // Everything of the admin, sign-in included, and the overlays it opens.
      KezinDesktopTheme(
        child: BlocConsumer<StaffSessionBloc, StaffSessionState>(
          listener: _onSessionChanged,
          builder: (context, state) => Stack(
            children: [
              Positioned.fill(
                child: AutoRouter.declarative(routes: (_) => _routes),
              ),
              if (state.staff == null)
                if (state.status case ErrorStateStatus(:final failure))
                  Positioned.fill(child: SessionErrorPage(failure: failure)),
            ],
          ),
        ),
      );
}
