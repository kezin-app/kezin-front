import 'package:admin_app/src/common/admin_app_localization_x.dart';
import 'package:admin_app/src/common/presentation/navigation/admin_root_route_resolver.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// The root of the admin content. It starts the session check when it is
/// first built; the desktop gate builds it only once the window has been
/// wide, so a narrow window never sends the request.
///
/// An auth-area deep link (such as the password setup link) is kept while
/// nobody is signed in, and dropped once a staff member is. A session the
/// server ended keeps the shell under the sign-in screen.
@RoutePage()
class RootNavigationScreen extends StatefulWidget {
  const RootNavigationScreen({super.key});

  @override
  State<RootNavigationScreen> createState() => _RootNavigationScreenState();
}

class _RootNavigationScreenState extends State<RootNavigationScreen> {
  bool _deepLinkRead = false;
  PageRouteInfo<dynamic>? _authDeepLink;
  PageRouteInfo<dynamic>? _mainDeepLink;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_deepLinkRead) return;
    _deepLinkRead = true;
    // The declarative router below never reads the routes the app was
    // opened with; they wait here as this route's pending children.
    final opened = [
      for (final match in context.routeData.pendingChildren)
        match.toPageRouteInfo(),
    ];
    _authDeepLink = adminAuthDeepLink(opened);
    _mainDeepLink = adminMainDeepLink(opened);
  }

  bool _deepLinkShown = false;

  /// The deep link opens the auth area once: when the session leaves the
  /// signed-out state after it was shown (a sign-in, a re-check), it is
  /// dropped, so a used setup link never comes back.
  List<PageRouteInfo<dynamic>> _routes(StaffSessionState state) {
    final signedOut = state.staff == null && state.status.isSuccess;
    if (!signedOut && (_deepLinkShown || state.staff != null)) {
      _authDeepLink = null;
    }
    // A section address opens after sign-in, once; a sign-out drops it.
    if (state.staff == null && !state.keepsShell && state.status.isSuccess) {
      _mainDeepLink = null;
    }
    final routes = adminRoutesForSessionState(
      state,
      authDeepLink: _authDeepLink,
      mainDeepLink: _mainDeepLink,
    );
    if (_authDeepLink != null &&
        routes.any((r) => identical(r, _authDeepLink))) {
      _deepLinkShown = true;
    }
    return routes;
  }

  @override
  void initState() {
    super.initState();
    context.read<StaffSessionBloc>().add(
      const StaffSessionEvent.checkRequested(),
    );
  }

  @override
  Widget build(BuildContext context) =>
      // Everything of the admin, sign-in included, and the overlays it opens.
      KezinDesktopTheme(
        child: BlocBuilder<StaffSessionBloc, StaffSessionState>(
          builder: (context, state) => Stack(
            children: [
              Positioned.fill(
                child: AutoRouter.declarative(
                  routes: (_) => _routes(state),
                ),
              ),
              if (state.staff == null)
                if (state.status case ErrorStateStatus(:final failure))
                  Positioned.fill(
                    child: ColoredBox(
                      color: context.kezinColors.surface,
                      child: AdminAnswerPageFrame(
                        child: KezinAnswerPage(
                          status: failure is NoConnectionFailure
                              ? KezinAnswerPageStatus.offline
                              : KezinAnswerPageStatus.error,
                          title: context.l10n.sessionLoadFailureTitle,
                          description: failure.messageTextOrDefault(context),
                          primaryActionLabel: context.l10n.retry,
                          onPrimaryAction: () =>
                              context.read<StaffSessionBloc>().add(
                                const StaffSessionEvent.checkRequested(),
                              ),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      );
}
