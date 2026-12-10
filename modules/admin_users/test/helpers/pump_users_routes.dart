import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_users/admin_users.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

/// Like `pumpAdminRoutes`, but with the `Material` ancestor the shell's
/// scaffold gives every screen in the real app (the shared helper has none,
/// so a text field or an ink well cannot build). With [navigate] false an
/// opened path is only recorded: a screen of another module is not mounted.
Future<AdminTestRouter> pumpUsersRoutes(
  WidgetTester tester, {
  required String path,
  Locale locale = const Locale('en'),
  Size size = adminContentSize,
  bool navigate = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = AdminTestRouter(adminUsersRoutes);
  addTearDown(router.dispose);
  final badges = AdminSectionBadges();
  addTearDown(badges.dispose);
  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(
          value: AdminPathOpener((opened) {
            router.openedPaths.add(opened);
            return navigate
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
        builder: (context, child) =>
            Scaffold(body: child ?? const SizedBox.shrink()),
        routerConfig: router.config(
          includePrefixMatches: true,
          deepLinkBuilder: (_) => DeepLink.path(path),
        ),
      ),
    ),
  );
  await tester.pump();
  return router;
}
