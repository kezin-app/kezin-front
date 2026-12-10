import 'package:admin_events/admin_events.dart';
import 'package:admin_events/src/common/config/constants/admin_events_navigation_paths.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

/// The four staff roles of BRQ-13 4.2. Super admin has the Admin's rights
/// (`admin-autonomous-decisions.md`, 201-5).
const allRoles = AdminStaffRole.values;

/// Roles that may add and remove attendance records after the window
/// (BRQ-13 4.2, R13): Admin (and super admin) and Moderator.
const correctingRoles = {
  AdminStaffRole.superAdmin,
  AdminStaffRole.admin,
  AdminStaffRole.moderator,
};

/// The interface languages the matrices run in.
const uiLocales = [Locale('en'), Locale('ru'), Locale('kk')];

/// The lookup screen.
const String listPath = AdminEventsNavigationPaths.list;

/// The card of the seeded event [eventId] (see `FakeEventSeed`).
String cardPath(String eventId, {String? caseId}) =>
    AdminEventsPaths.eventOf(eventId, caseId: caseId);

/// Starts the seeded fake server with [role] signed in, runs [prepare] (to
/// hold or fail a call before the first request) and pumps the real events
/// routes at [path] in [locale] on the shell's content size.
///
/// The shell gives its content area a `Scaffold` (surface, snackbars); the
/// shared `pumpAdminRoutes` has none, so the screen is pumped here with one.
Future<AdminTestRouter> pumpEvents(
  WidgetTester tester, {
  required AdminStaffRole role,
  required String path,
  Locale locale = const Locale('en'),
  void Function()? prepare,
}) async {
  final environment = await AdminFakeEnvironment.create(role: role);
  addTearDown(environment.dispose);
  prepare?.call();
  tester.view.physicalSize = adminContentSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = AdminTestRouter(adminEventsRoutes);
  addTearDown(router.dispose);
  final badges = AdminSectionBadges();
  addTearDown(badges.dispose);
  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(
          value: AdminPathOpener((opened) {
            router.openedPaths.add(opened);
            // Other sections are not in this router: only record the path.
            return opened.startsWith(listPath)
                ? router.navigatePath(opened)
                : Future<void>.value();
          }),
        ),
        RepositoryProvider.value(value: badges),
      ],
      child: MaterialApp.router(
        theme: KezinTheme.light(),
        locale: locale,
        localizationsDelegates: adminTestLocalizationsDelegates,
        supportedLocales: adminTestLocales,
        builder: (context, child) => Scaffold(body: child),
        routerConfig: router.config(
          includePrefixMatches: true,
          deepLinkBuilder: (_) => DeepLink.path(path),
        ),
      ),
    ),
  );
  await tester.pump();
  await settleAdmin(tester);
  return router;
}

/// A snackbar of the screen (`KezinSnackbar`) that says [message].
Finder snackbarSaying(String message) => find.descendant(
  of: find.byType(SnackBar),
  matching: find.text(message),
);
