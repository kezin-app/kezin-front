import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The localizations of [locale], for texts a test looks up by key.
AdminModerationLocalizations moderationL10n(Locale locale) =>
    lookupAdminModerationLocalizations(locale);

/// The language the role and status matrices run in besides English.
const Locale queueUiRu = Locale('ru');

/// Every interface language of the admin.
const List<Locale> queueUiLocales = [Locale('en'), queueUiRu, Locale('kk')];

/// Starts the admin modules on the seeded fakes with [role] signed in, and
/// pumps the real moderation screen at [path] of the moderation routes.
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
  Size size = adminContentSize,
  StaffWebPushGateway? webPush,
  void Function()? beforePump,
  bool settle = true,
  List<AutoRoute> extraRoutes = const [],
}) async {
  final environment = await tester.runAsync(
    () => AdminFakeEnvironment.create(role: role, webPush: webPush),
  );
  if (environment == null) fail('the admin environment did not start');
  addTearDown(() async {
    await tester.runAsync(environment.dispose);
  });
  beforePump?.call();
  final router = await pumpAdminRoutes(
    tester,
    routes: [...adminModerationRoutes, ...extraRoutes],
    path: path,
    locale: locale,
    size: size,
  );
  if (settle) await settleAdmin(tester);
  return router;
}

/// The link to [label] in the section navigation of the page.
Finder sectionLink(String label) => find.descendant(
  of: find.byType(KezinSectionNavigation),
  matching: find.text(label),
);

/// Chooses [option] in the filter [label] above a table.
Future<void> chooseFilter(
  WidgetTester tester,
  String label,
  String option,
) async {
  await tester.tap(
    find.byWidgetPredicate(
      (widget) => widget is KezinSelectField && widget.label == label,
      description: 'the filter "$label"',
    ),
  );
  await settleAdmin(tester);
  // The open list is the last thing drawn.
  await tester.tap(find.text(option).last);
  await settleAdmin(tester);
}
