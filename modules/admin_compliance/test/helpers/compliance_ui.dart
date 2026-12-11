import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

/// The locales every screen is pumped in.
const complianceLocales = [Locale('en'), Locale('ru'), Locale('kk')];

/// The generated texts of the locale a test pumps.
AdminComplianceLocalizations textsOf(Locale locale) =>
    lookupAdminComplianceLocalizations(locale);

/// Starts every admin module on the seeded fakes, signs [role] in and pumps
/// the real screen at [path] of the compliance section through its real
/// routes. [pathFor] builds the path from the environment (to seed an
/// object first). [prepare] runs before the screen is pumped (hold or fail a
/// call). Without [settle] the first load is still running. The environment is
/// disposed when the test ends.
Future<AdminTestRouter> pumpComplianceScreen(
  WidgetTester tester, {
  required AdminStaffRole role,
  String? path,
  String Function(AdminFakeEnvironment environment)? pathFor,
  Locale locale = const Locale('en'),
  void Function(AdminFakeEnvironment environment)? prepare,
  bool settle = true,
}) async {
  final environment = await AdminFakeEnvironment.create(role: role);
  addTearDown(environment.dispose);
  prepare?.call(environment);
  final router = await pumpAdminRoutes(
    tester,
    routes: adminComplianceRoutes,
    path: pathFor?.call(environment) ?? path ?? '',
    locale: locale,
    // The shell's page background, which gives the text fields of a page
    // their Material ancestor.
    wrap: (app) =>
        Material(color: KezinTheme.light().colorScheme.surface, child: app),
  );
  installSnackbarHost(tester);
  if (settle) await settleAdmin(tester);
  return router;
}

/// The labels of every text button on the screen: what a staff member can
/// press besides the icon buttons of the table pagination.
List<String> actionLabels(WidgetTester tester) => [
  for (final button in tester.widgetList<KezinButton>(find.byType(KezinButton)))
    button.label,
];

/// A text button inside the open dialog, not the one of the same name on the
/// page behind it.
Finder dialogButton(String label) => find.descendant(
  of: find.byWidgetPredicate((widget) => widget is KezinDialog),
  matching: find.widgetWithText(KezinButton, label),
);

/// A text button on the page itself.
Finder pageButton(String label) => find.widgetWithText(KezinButton, label);

/// `pumpAdminRoutes` pumps a page without the shell's Scaffold, so a
/// snackbar raised by a page would have no Scaffold to show in. This adds an
/// invisible one to the root navigator's overlay: it registers with the
/// app's ScaffoldMessenger and shows the snackbars, and ignores pointers so
/// the page behind stays usable.
void installSnackbarHost(WidgetTester tester) {
  tester
      .state<OverlayState>(find.byType(Overlay).first)
      .insert(
        OverlayEntry(
          builder: (_) => const IgnorePointer(
            child: Scaffold(
              backgroundColor: Color(0x00000000),
              body: SizedBox.shrink(),
            ),
          ),
        ),
      );
}
