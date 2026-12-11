import 'package:admin_test_support/admin_test_support.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../support/analytics_ui.dart';

/// The layout of the metrics screens in the content area of the 1440 page
/// with the sidebar open (1440 - 264 - 2 x 32).
void main() {
  const contentSize = Size(1112, 900);
  const screens = {
    'metrics': metricsPath,
    'funnel': funnelPath,
    'users from Kazakhstan': userCountsPath,
  };

  for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
    for (final entry in screens.entries) {
      testWidgets('no table of ${entry.key} scrolls sideways '
          '(${locale.languageCode})', (tester) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: entry.value,
          locale: locale,
        );
        tester.view.physicalSize = contentSize;
        await tester.pump();

        final scrollables = find.descendant(
          of: find.byWidgetPredicate((widget) => widget is KezinTable),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.right,
          ),
        );
        expect(scrollables, findsWidgets);
        for (final state in tester.stateList<ScrollableState>(scrollables)) {
          // The text of the period field scrolls inside its own input.
          if (state.context.findAncestorWidgetOfExactType<EditableText>() !=
              null) {
            continue;
          }
          expect(state.position.maxScrollExtent, 0);
        }
      });
    }
  }

  for (final entry in screens.entries) {
    testWidgets('${entry.key} shows no empty state before the first load', (
      tester,
    ) async {
      await openAnalytics(
        tester,
        role: AdminStaffRole.admin,
        path: entry.value,
        settle: false,
      );
      final l10n = analyticsL10n(const Locale('en'));
      for (var frame = 0; frame < 3; frame++) {
        for (final title in [
          l10n.metricsWeeklyEmptyTitle,
          l10n.metricsEventsEmptyTitle,
          l10n.funnelEmptyTitle,
          l10n.userCountsEmptyTitle,
        ]) {
          expect(find.text(title), findsNothing);
        }
        await tester.pump();
      }
      await settleAdmin(tester);
    });
  }
}
