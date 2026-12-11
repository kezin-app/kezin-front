import 'package:admin_compliance/src/common/config/constants/admin_compliance_navigation_paths.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../helpers/compliance_ui.dart';

/// The layout of the compliance screens in the content area of the 1440 page
/// with the sidebar open (1440 - 264 - 2 x 32).
void main() {
  const contentSize = Size(1112, 900);
  const screens = {
    'the action log': AdminComplianceNavigationPaths.actionLog,
    'the access log': AdminComplianceNavigationPaths.accessLog,
    'the incidents': AdminComplianceNavigationPaths.incidents,
    'the legal documents': AdminComplianceNavigationPaths.legalDocuments,
    'the server configuration': AdminComplianceNavigationPaths.serverConfig,
  };

  void expectNoSidewaysScroll(WidgetTester tester) {
    final scrollables = find.descendant(
      of: find.byWidgetPredicate((widget) => widget is KezinTable),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.right,
      ),
    );
    expect(scrollables, findsWidgets);
    for (final state in tester.stateList<ScrollableState>(scrollables)) {
      expect(state.position.maxScrollExtent, 0);
    }
  }

  for (final locale in complianceLocales) {
    for (final entry in screens.entries) {
      testWidgets('no table of ${entry.key} scrolls sideways '
          '(${locale.languageCode})', (tester) async {
        await pumpComplianceScreen(
          tester,
          role: AdminStaffRole.superAdmin,
          path: entry.value,
          locale: locale,
        );
        tester.view.physicalSize = contentSize;
        await tester.pump();
        expectNoSidewaysScroll(tester);

        final calendar = find.text(textsOf(locale).serverConfigTabCalendar);
        if (calendar.evaluate().isNotEmpty) {
          await tester.tap(calendar);
          await settleAdmin(tester);
          expectNoSidewaysScroll(tester);
        }
      });
    }
  }

  for (final entry in screens.entries) {
    testWidgets('${entry.key} show no empty state before the first load', (
      tester,
    ) async {
      await pumpComplianceScreen(
        tester,
        role: AdminStaffRole.superAdmin,
        path: entry.value,
        settle: false,
      );
      final l10n = textsOf(const Locale('en'));
      for (var frame = 0; frame < 3; frame++) {
        for (final title in {
          l10n.actionLogEmptyTitle,
          l10n.accessLogEmptyTitle,
          l10n.incidentsEmptyTitle,
          l10n.legalEmptyTitle,
          l10n.parametersEmptyTitle,
        }) {
          expect(find.text(title), findsNothing);
        }
        await tester.pump();
      }
      await settleAdmin(tester);
    });
  }
}
