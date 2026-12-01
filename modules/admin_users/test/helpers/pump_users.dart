import 'package:admin_users/admin_users.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Pumps [child] on a 1800 x 1000 desktop window under the module's
/// localizations (English) and the Kezin theme.
Future<void> pumpUsers(
  WidgetTester tester,
  Widget child, {
  Widget Function(Widget child)? wrap,
}) async {
  tester.view.physicalSize = const Size(1800, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = MaterialApp(
    theme: KezinTheme.light(),
    locale: const Locale('en'),
    localizationsDelegates: const [
      ...GlobalMaterialLocalizations.delegates,
      AdminUsersLocalizations.delegate,
      DesignSystemLocalizations.delegate,
      SharedLocalizations.delegate,
    ],
    supportedLocales: AdminUsersLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
  await tester.pumpWidget(wrap == null ? app : wrap(app));
  await settle(tester);
}

/// Timed pumps: a snackbar or a progress line never lets `pumpAndSettle`
/// finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
