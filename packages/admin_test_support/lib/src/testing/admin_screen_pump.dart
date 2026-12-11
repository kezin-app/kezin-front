import 'package:admin_analytics/admin_analytics.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_events/admin_events.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_places/admin_places.dart';
import 'package:admin_test_support/src/testing/admin_test_router.dart';
import 'package:admin_users/admin_users.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';

/// The localizations of every admin module, the shared ones and the design
/// system's.
const List<LocalizationsDelegate<Object?>> adminTestLocalizationsDelegates = [
  ...GlobalMaterialLocalizations.delegates,
  AdminAuthLocalizations.delegate,
  AdminUsersLocalizations.delegate,
  AdminModerationLocalizations.delegate,
  AdminEventsLocalizations.delegate,
  AdminPlacesLocalizations.delegate,
  AdminAnalyticsLocalizations.delegate,
  AdminComplianceLocalizations.delegate,
  DesignSystemLocalizations.delegate,
  SharedLocalizations.delegate,
];

/// The interface languages of the Web Admin.
const List<Locale> adminTestLocales = [
  Locale('en'),
  Locale('ru'),
  Locale('kk'),
];

/// The content area of the shell on a 1280 px desktop window: the window
/// less the expanded sidebar (`KezinSize.sidebarExpandedWidth`). Screens
/// must lay out here without overflow in every interface language.
const Size adminContentSize = Size(1280 - KezinSize.sidebarExpandedWidth, 900);

/// The content area of a 1440 page, where the tables show all row buttons.
const Size adminWideContentSize = Size(
  1440 - KezinSize.sidebarExpandedWidth,
  900,
);

/// Pumps the real screen at [path] (an absolute admin path, `/home/…`) of
/// [routes] (a module's route list) on [size] (the shell's content area by
/// default), in [locale], with
/// what the shell provides to every screen. The screen creates its real
/// blocs from the container, so start an `AdminFakeEnvironment` first.
///
/// [mountedAt] is `/` for the routes beside the shell (sign-in).
/// [wrap] adds providers above the app, for a screen that needs more than
/// the path opener and the section badges.
Future<AdminTestRouter> pumpAdminRoutes(
  WidgetTester tester, {
  required List<AutoRoute> routes,
  required String path,
  String mountedAt = '/home',
  Locale locale = const Locale('en'),
  Size size = adminContentSize,
  Widget Function(Widget app)? wrap,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = AdminTestRouter(routes, mountedAt: mountedAt);
  addTearDown(router.dispose);
  final badges = AdminSectionBadges();
  addTearDown(badges.dispose);
  final app = MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(
        value: AdminPathOpener((opened) {
          router.openedPaths.add(opened);
          return router.navigatePath(opened);
        }),
      ),
      RepositoryProvider.value(value: badges),
    ],
    child: MaterialApp.router(
      theme: KezinTheme.light(),
      locale: locale,
      localizationsDelegates: adminTestLocalizationsDelegates,
      supportedLocales: adminTestLocales,
      // The shell gives every section screen a Scaffold (snackbars need
      // one); so does the test.
      builder: (context, child) => Scaffold(body: child),
      routerConfig: router.config(
        includePrefixMatches: true,
        deepLinkBuilder: (_) => DeepLink.path(path),
      ),
    ),
  );
  await tester.pumpWidget(wrap == null ? app : wrap(app));
  await tester.pump();
  return router;
}
