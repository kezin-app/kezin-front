import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/presentation/screens/feed_tab_screen.dart';
import 'package:client_app/src/common/presentation/screens/main_navigation_screen.dart';
import 'package:client_app/src/common/presentation/screens/my_events_tab_screen.dart';
import 'package:client_app/src/common/presentation/screens/notifications_tab_screen.dart';
import 'package:client_app/src/common/presentation/screens/profile_tab_screen.dart';
import 'package:client_app/src/common/presentation/screens/profile_wall_screen.dart';
import 'package:client_app/src/common/presentation/screens/request_wall_screen.dart';
import 'package:client_app/src/common/presentation/screens/root_navigation_screen.dart';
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

part 'client_app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientAppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    // Over the whole app, pushed by the phone verification gate (Story
    // 101.4, D5).
    ...clientAuthPhoneVerificationRoutes,
    // Over the whole app, pushed for the risk acknowledgment (Story 104.1).
    ...clientAuthRiskAcknowledgmentRoutes,
    // Over the whole app, pushed by the `ProfileRouteContract` opener (Story
    // 102.2, D2): the public profile, or the wall for a guest.
    ...clientFeedRoutes,
    ...clientProfilePublicRoutes,
    // Over the whole app, pushed by the `EventRouteContract` opener (Story
    // 103.2, D5): guests and users open the same event page.
    ...clientChatsRoutes,
    // Pushed by the `NotificationSettingsRouteContract` opener (Story 110.4).
    ...clientNotificationsRoutes,
    ...clientEventsPublicRoutes,
    ...clientEventsOrganizerRoutes,
    // Over the whole app, pushed by the openers of the report, block and
    // appeal contracts (Epic 111).
    ...clientSafetyRoutes,
    // Over the whole app, pushed by the `EventQrRouteContract` opener (Story
    // 108.1): the Organizer's QR code.
    ...clientAttendanceRoutes,
    ...clientEventsSharingRoutes,
    AutoRoute(page: ProfileWallRoute.page, path: '/profile-wall'),
    AutoRoute(page: RequestWallRoute.page, path: '/request-wall'),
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
                  page: ProfileTabShellRoute.page,
                  path: '',
                  initial: true,
                  meta: const {'showBottomNav': true},
                  children: [
                    AutoRoute(
                      page: UserProfileRoute.page,
                      path: '',
                      initial: true,
                      meta: const {'showBottomNav': true},
                    ),
                    AutoRoute(page: UserProfileEditRoute.page, path: 'edit'),
                    AutoRoute(page: ProfileEditorRoute.page, path: 'editor'),
                    ...clientPreferencesRoutes,
                    AutoRoute(page: SessionsRoute.page, path: 'devices'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ];
}
