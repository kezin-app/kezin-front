import 'package:admin_events/src/common/config/constants/admin_events_navigation_paths.dart';
import 'package:admin_events/src/features/events/presentation/screens/admin_event_screen.dart';
import 'package:admin_events/src/features/events/presentation/screens/admin_events_screen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/admin_navigation.dart';

part 'admin_events_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AdminEventsRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => adminEventsRoutes;
}

/// The host of the events section: an empty page with the section's own
/// router, so the section keeps its own stack of screens (the lookup, a card
/// opened from it, ...) while the user is in another section.
const adminEventsShellRoute = EmptyShellRoute('AdminEventsShellRoute');

/// The events section, under the path segment of `AdminSection.events`: the
/// section's host route with its screens below it. `apps/admin_app` lists it
/// among the shell's children and as one of the shell's tabs
/// (`AdminAppRouter.sectionTabs`) before the `:section` catch-all; the
/// shell's role gate covers it.
final List<AutoRoute> adminEventsRoutes = [
  AutoRoute(
    page: adminEventsShellRoute.page,
    path: AdminSection.events.segment,
    children: [
      AutoRoute(
        page: AdminEventsRoute.page,
        path: AdminEventsNavigationPaths.listSegment,
        initial: true,
      ),
      AutoRoute(
        page: AdminEventRoute.page,
        path: AdminEventsPaths.eventSegment,
      ),
    ],
  ),
];
