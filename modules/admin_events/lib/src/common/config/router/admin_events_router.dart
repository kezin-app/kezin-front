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
        path: AdminEventsPaths.listSegment,
        initial: true,
      ),
      AutoRoute(
        page: AdminEventRoute.page,
        path: AdminEventsPaths.eventSegment,
      ),
    ],
  ),
];

/// The paths of the events section under `/home`.
abstract final class AdminEventsPaths {
  /// The segments below the section's own, in its router.
  static const listSegment = '';
  static const eventSegment = ':eventId';

  static const list = 'events';

  /// The absolute path of one event card; [caseId] is the case it is opened
  /// from.
  static String eventOf(String eventId, {String? caseId}) {
    final base = '/home/$list/${Uri.encodeComponent(eventId)}';
    return caseId == null
        ? base
        : '$base?caseId=${Uri.encodeQueryComponent(caseId)}';
  }
}

/// Registers what opens an event card in [registry], so a case or a profile
/// opens its event (ADMIN-MODULES.md §4). [open] opens an absolute path of
/// the admin router; `apps/admin_app` passes its own router's.
void registerAdminEventsRoutes(
  AdminRouteRegistry registry,
  void Function(String path) open,
) {
  registry.register<AdminEventRouteContract>(
    (contract) => open(
      AdminEventsPaths.eventOf(contract.eventId, caseId: contract.caseId),
    ),
  );
}
