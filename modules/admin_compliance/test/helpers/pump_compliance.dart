import 'package:admin_compliance/admin_compliance.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

const complianceDelegates = <LocalizationsDelegate<dynamic>>[
  ...GlobalMaterialLocalizations.delegates,
  AdminComplianceLocalizations.delegate,
  DesignSystemLocalizations.delegate,
  SharedLocalizations.delegate,
];

/// Lets loading, dialogs and animations finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Pumps [child] on a wide desktop window in the English interface.
Future<void> pumpCompliance(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(2200, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: KezinTheme.light(),
      locale: locale,
      localizationsDelegates: complianceDelegates,
      supportedLocales: AdminComplianceLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}
