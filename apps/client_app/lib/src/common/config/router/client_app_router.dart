import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/config/router/client_app_route_guard.dart';
import 'package:client_app/src/common/presentation/screens/deletion_notice_gate_screen.dart';
import 'package:client_app/src/common/presentation/screens/feed_tab_screen.dart';
import 'package:client_app/src/common/presentation/screens/main_navigation_screen.dart';
import 'package:client_app/src/common/presentation/screens/my_events_tab_screen.dart';
import 'package:client_app/src/common/presentation/screens/notifications_tab_screen.dart';
import 'package:client_app/src/common/presentation/screens/profile_tab_screen.dart';
import 'package:client_app/src/common/presentation/screens/profile_wall_screen.dart';
import 'package:client_app/src/common/presentation/screens/request_wall_screen.dart';
import 'package:client_app/src/common/presentation/screens/root_navigation_screen.dart';
import 'package:client_app/src/common/presentation/screens/sign_in_gate_screen.dart';
import 'package:client_app/src/common/presentation/screens/sign_up_gate_screen.dart';
import 'package:client_app/src/common/presentation/screens/splash_screen.dart';
import 'package:client_app/src/common/presentation/screens/user_profile_screen.dart';
import 'package:client_attendance/client_attendance.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_chats/client_chats.dart';
import 'package:client_events/client_events.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_safety/client_safety.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

part 'client_app_router.gr.dart';

/// Root paths of the sign-in flow and the registration presented above a
/// page pushed over the root. Only the `AuthFlowPresenter` opens them.
const String _signInFlowPath = '/sign-in-flow';
const String _registrationFlowPath = '/sign-up-flow';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientAppRouter extends RootStackRouter {
  ClientAppRouter({required this.routeGuard});

  /// Decides what a path does for a guest and for the gate paths (see
  /// [ClientAppRouteGuard]).
  final ClientAppRouteGuard routeGuard;

  @override
  List<AutoRouteGuard> get guards => [routeGuard];

  @override
  List<AutoRoute> get routes => [
    // Over the whole app, pushed by the phone verification gate (Story
    // 101.4, D5).
    ...clientAuthPhoneVerificationRoutes,
    // Over the whole app, pushed for the risk acknowledgment (Story 104.1).
    ...clientAuthRiskAcknowledgmentRoutes,
    // Over the whole app, opened by path (`ClientProfilePaths`, Story 102.2,
    // D2): the public profile, or the wall for a guest.
    ...clientFeedRoutes,
    ...clientProfilePublicRoutes,
    // Over the whole app, opened by path (`ClientEventsPaths`, Story 103.2,
    // D5): guests and users open the same event page.
    ...clientChatsRoutes,
    // Opened by path (`ClientNotificationsPaths`, Story 110.4).
    ...clientNotificationsRoutes,
    ...clientEventsPublicRoutes,
    ...clientEventsOrganizerRoutes,
    // Over the whole app, opened by the report, block and appeal paths
    // (`ClientSafetyPaths`, Epic 111).
    ...clientSafetyRoutes,
    // Over the whole app, opened by path (`ClientAttendancePaths`, Story
    // 108.1): the Organizer's QR code.
    ...clientAttendanceRoutes,
    ...clientEventsSharingRoutes,
    // The sign-in flow and the registration above a page pushed over the
    // root, which hides the ones of the root stack (`AuthFlowPresenter`).
    ...clientAuthFlowRoutesAt(
      signInPath: _signInFlowPath,
      registrationPath: _registrationFlowPath,
    ),
    AutoRoute(page: ProfileWallRoute.page, path: ClientAppPaths.profileWall),
    AutoRoute(page: RequestWallRoute.page, path: ClientAppPaths.requestWall),
    // Gate paths: the guard turns them into root stack state and blocks the
    // navigation, so their pages are never built.
    AutoRoute(page: SignInGateRoute.page, path: ClientAuthPaths.signIn),
    AutoRoute(page: SignUpGateRoute.page, path: ClientAuthPaths.signUp),
    AutoRoute(
      page: DeletionNoticeGateRoute.page,
      path: ClientAuthPaths.deletionNotice,
    ),
    AutoRoute(
      page: RootNavigationRoute.page,
      path: '/',
      initial: true,
      children: [
        AutoRoute(page: SplashRoute.page, path: 'splash'),
        ...clientAuthRoutes,
        ...clientProfileRootRoutes,
        // BRQ-01 R18: Feed · My events · ⊕ · Notifications · Profile, in
        // the order of `ClientMainTab` (⊕ is an action, not a tab).
        AutoRoute(
          page: MainNavigationRoute.page,
          path: 'home',
          children: [
            AutoRoute(
              page: FeedTabRoute.page,
              path: '',
              initial: true,
              meta: const {'showBottomNav': true},
            ),
            AutoRoute(
              page: MyEventsTabRoute.page,
              path: 'my-events',
              meta: const {'showBottomNav': true},
            ),
            AutoRoute(
              page: NotificationsTabRoute.page,
              path: 'notifications',
              meta: const {'showBottomNav': true},
            ),
            AutoRoute(
              page: ProfileTabRoute.page,
              path: 'profile',
              meta: const {'showBottomNav': true},
              children: [
                AutoRoute(
                  page: UserProfileRoute.page,
                  path: '',
                  initial: true,
                  meta: const {'showBottomNav': true},
                ),
                AutoRoute(page: ProfileEditorRoute.page, path: 'editor'),
                ...clientPreferencesRoutes,
                AutoRoute(page: SessionsRoute.page, path: 'devices'),
              ],
            ),
          ],
        ),
      ],
    ),
  ];
}
