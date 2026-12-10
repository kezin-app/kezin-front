import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';

/// The localizations of [locale], for texts a test looks up by key.
AdminModerationLocalizations moderationL10n(Locale locale) =>
    lookupAdminModerationLocalizations(locale);

/// The language the role and status matrices run in besides English.
const Locale queueUiRu = Locale('ru');

/// Every interface language of the admin.
const List<Locale> queueUiLocales = [Locale('en'), queueUiRu, Locale('kk')];

/// Starts the admin modules on the seeded fakes with [role] signed in, and
/// pumps the real moderation screen at [path] of the moderation routes, in
/// a `Scaffold` like the shell's, so a snackbar a screen shows is on the
/// screen (`pumpAdminRoutes` mounts none).
///
/// [beforePump] runs once the fakes are in place and before the screen is
/// built (to hold or fail its first load); [settle] false returns right
/// after the first frame.
///
/// The environment is built outside the fake clock (the container starts
/// asynchronous modules) and disposed when the test ends.
Future<AdminTestRouter> pumpModerationScreen(
  WidgetTester tester, {
  required AdminStaffRole role,
  required String path,
  Locale locale = const Locale('en'),
  StaffWebPushGateway? webPush,
  void Function()? beforePump,
  bool settle = true,
}) async {
  final environment = (await tester.runAsync(
    () => AdminFakeEnvironment.create(role: role, webPush: webPush),
  ))!;
  addTearDown(() async {
    await tester.runAsync(environment.dispose);
  });
  beforePump?.call();
  tester.view.physicalSize = adminContentSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = AdminTestRouter(adminModerationRoutes);
  addTearDown(router.dispose);
  final badges = AdminSectionBadges();
  addTearDown(badges.dispose);
  await tester.pumpWidget(
    MultiRepositoryProvider(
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
        builder: (context, child) => Scaffold(body: child),
        routerConfig: router.config(
          includePrefixMatches: true,
          deepLinkBuilder: (_) => DeepLink.path(path),
        ),
      ),
    ),
  );
  await tester.pump();
  if (settle) await settleAdmin(tester);
  return router;
}
