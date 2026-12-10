import 'package:admin_test_support/admin_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../helpers/accessibility.dart';
import '../../support/analytics_ui.dart';

/// The tabs of the metrics section and the layout of its three screens
/// (BRQ-13 4.2, S4, S8, R12, NFR-06; decisions 206-1 and 206-3).
void main() {
  group('layout at the shell content size, in every language', () {
    const allLocales = [Locale('en'), Locale('ru'), Locale('kk')];
    const screens = {
      'metrics': metricsPath,
      'funnel': funnelPath,
      'users from Kazakhstan': userCountsPath,
    };
    for (final locale in allLocales) {
      for (final entry in screens.entries) {
        testWidgets('${entry.key} pumps without an exception '
            '(${locale.languageCode})', (tester) async {
          await openAnalytics(
            tester,
            role: AdminStaffRole.admin,
            path: entry.value,
            locale: locale,
          );
          expect(tester.takeException(), isNull);
          expect(find.byType(KezinTabs), findsOneWidget);
          final forbidden = RegExp(
            'проверено|безопасно|checked',
            caseSensitive: false,
          );
          for (final text in allTexts(tester)) {
            expect(forbidden.hasMatch(text), isFalse, reason: '"$text"');
          }
        });
      }
    }
  });

  group('tabs by role', () {
    for (final locale in matrixLocales) {
      final l10n = analyticsL10n(locale);

      testWidgets('an Admin has three tabs and moves between them '
          '(${locale.languageCode})', (tester) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: metricsPath,
          locale: locale,
        );
        final tabs = tester.widget<KezinTabs>(find.byType(KezinTabs));
        expect(
          [for (final tab in tabs.tabs) tab.label],
          [
            l10n.analyticsTabMetrics,
            l10n.analyticsTabFunnel,
            l10n.analyticsTabUserCounts,
          ],
        );
        expect(tabs.semanticLabel, l10n.analyticsTabsLabel);
        await tester.tap(find.text(l10n.analyticsTabFunnel));
        await settleAdmin(tester);
        expect(find.text(l10n.funnelNoteTitle), findsOneWidget);
        await tester.tap(find.text(l10n.analyticsTabUserCounts));
        await settleAdmin(tester);
        expect(find.text(l10n.userCountsSummaryTitle), findsOneWidget);
        await tester.tap(find.text(l10n.analyticsTabMetrics));
        await settleAdmin(tester);
        expect(find.text(l10n.metricsAttendanceTitle), findsOneWidget);
      });

      testWidgets('a Moderator has Metrics and Funnel only '
          '(${locale.languageCode})', (tester) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.moderator,
          path: metricsPath,
          locale: locale,
        );
        final tabs = tester.widget<KezinTabs>(find.byType(KezinTabs));
        expect(
          [for (final tab in tabs.tabs) tab.label],
          [
            l10n.analyticsTabMetrics,
            l10n.analyticsTabFunnel,
          ],
        );
        await tester.tap(find.text(l10n.analyticsTabFunnel));
        await settleAdmin(tester);
        expect(find.text(l10n.funnelNoteTitle), findsOneWidget);
        expect(find.text(l10n.analyticsTabUserCounts), findsNothing);
      });

      testWidgets('Support has no tabs, the section is not available '
          '(${locale.languageCode})', (tester) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.support,
          path: metricsPath,
          locale: locale,
        );
        expect(find.byType(KezinTabs), findsNothing);
      });
    }
  });

  group('WCAG 2.2 AA on the seeded screens', () {
    const screens = {
      'metrics': metricsPath,
      'funnel': funnelPath,
      'users from Kazakhstan': userCountsPath,
    };
    for (final entry in screens.entries) {
      testWidgets('${entry.key} meets the guidelines', (tester) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: entry.value,
        );
        await expectMeetsWcagAa(tester);
      });
    }
  });
}
