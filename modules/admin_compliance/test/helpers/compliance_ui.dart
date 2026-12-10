import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

/// The locales every screen is pumped in.
const complianceLocales = [Locale('en'), Locale('ru'), Locale('kk')];

/// The generated texts of the locale a test pumps.
AdminComplianceLocalizations textsOf(Locale locale) =>
    lookupAdminComplianceLocalizations(locale);

/// Starts every admin module on the seeded fakes, signs [role] in and pumps
/// the real screen at [path] of the compliance section through its real
/// routes. [prepare] runs before the screen is pumped (hold or fail a call).
/// The environment is disposed when the test ends.
Future<AdminTestRouter> pumpComplianceScreen(
  WidgetTester tester, {
  required AdminStaffRole role,
  required String path,
  Locale locale = const Locale('en'),
  void Function(AdminFakeEnvironment environment)? prepare,
}) async {
  final environment = await AdminFakeEnvironment.create(role: role);
  addTearDown(environment.dispose);
  prepare?.call(environment);
  final router = await pumpAdminRoutes(
    tester,
    routes: adminComplianceRoutes,
    path: path,
    locale: locale,
  );
  await settleAdmin(tester);
  return router;
}

/// The labels of every text button on the screen: what a staff member can
/// press besides the icon buttons of the table pagination.
List<String> actionLabels(WidgetTester tester) => [
  for (final button in tester.widgetList<KezinButton>(find.byType(KezinButton)))
    button.label,
];
