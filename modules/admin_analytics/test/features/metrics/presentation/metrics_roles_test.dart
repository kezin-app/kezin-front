// The fake servers live in another package's `src/`.

import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_analytics/src/features/metrics/presentation/widgets/metrics_view.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_analytics/features/metrics/data/datasources/fake_metrics_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../support/analytics_ui.dart';

/// Who sees what on `/home/metrics` (BRQ-13 4.2 Actors, S8, R11):
/// Admin (and super admin) read the metrics and export; a Moderator views
/// the metrics and has no bulk export (and no users-from-Kazakhstan tab);
/// Support has no access.
void main() {
  for (final locale in matrixLocales) {
    group('metrics screen by role (${locale.languageCode})', () {
      final l10n = analyticsL10n(locale);

      bool isExport(Widget widget, String label) =>
          widget is KezinButton && widget.semanticLabel == label;

      final rules = <ShownWhen<AdminStaffRole>>[
        ShownWhen(
          'Weekly Attended Participations by week',
          brq: 'BRQ-13 4.2 (view metrics), S8 step 1',
          when: analyticsReaders,
          finder: () => find.byWidgetPredicate(
            (w) => w is KezinTable<WeeklyMetric>,
          ),
        ),
        ShownWhen(
          'Attendance Rate per event table',
          brq: 'BRQ-13 S8 step 3, AC18',
          when: analyticsReaders,
          finder: () => find.text(l10n.metricsAttendanceTitle),
        ),
        ShownWhen(
          'Fill Rate per event table',
          brq: 'BRQ-13 S8 step 3, AC18',
          when: analyticsReaders,
          finder: () => find.text(l10n.metricsFillTitle),
        ),
        ShownWhen(
          'period field',
          brq: 'BRQ-13 S8 step 1',
          when: analyticsReaders,
          finder: () => find.byType(KezinDateRangeField),
        ),
        ShownWhen(
          'event type, category and recording status filters',
          brq: 'BRQ-13 S8 step 2',
          when: analyticsReaders,
          finder: () => find.text(l10n.metricsFilterRecording),
        ),
        ShownWhen(
          'time of the last recalculation',
          brq: 'BRQ-13 S8 step 4',
          when: analyticsReaders,
          finder: () => findTextLike(l10n.metricsLastRecalculated),
        ),
        ShownWhen(
          'Export CSV of Weekly Attended Participations',
          brq: 'BRQ-13 4.2 (bulk export is Admin only), R11, S8 step 5',
          when: analyticsAdmins,
          finder: () => find.byWidgetPredicate(
            (w) => isExport(w, l10n.metricsExportWeeklySemantics),
          ),
        ),
        ShownWhen(
          'Export CSV of the per-event figures',
          brq: 'BRQ-13 4.2 (bulk export is Admin only), R11, S8 step 5',
          when: analyticsAdmins,
          finder: () => find.byWidgetPredicate(
            (w) => isExport(w, l10n.metricsExportEventsSemantics),
          ),
        ),
        ShownWhen(
          'tab Metrics',
          brq: 'BRQ-13 4.2, decision 206-1 (tabs)',
          when: analyticsReaders,
          finder: () => find.text(l10n.analyticsTabMetrics),
        ),
        ShownWhen(
          'tab Funnel',
          brq: 'BRQ-14 S4 for readers of the metrics, decision 206-1',
          when: analyticsReaders,
          finder: () => find.text(l10n.analyticsTabFunnel),
        ),
        ShownWhen(
          'tab Users from Kazakhstan',
          brq: 'BRQ-13 S4, 4.2, decision 206-3 (who sees the tab)',
          when: analyticsAdmins,
          finder: () => find.text(l10n.analyticsTabUserCounts),
        ),
        ShownWhen(
          'Not available for your role state',
          brq: 'BRQ-13 4.2 (Support has no metrics), R11, 4.6',
          when: const {AdminStaffRole.support},
          finder: () => find.byType(AdminNotAvailableState),
        ),
      ];

      for (final role in AdminStaffRole.values) {
        testWidgets('${role.name} sees what its role allows', (tester) async {
          await openAnalytics(
            tester,
            role: role,
            path: metricsPath,
            locale: locale,
          );
          expect(find.byType(MetricsView), findsOneWidget);
          expectShownWhen(rules, role);
        });
      }

      testWidgets('Support makes no request: refused before the server', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.support,
          path: metricsPath,
          locale: locale,
        );
        final calls = FakeCallControl.instance;
        expect(calls.calls(FakeMetricsRemoteDataSource.weeklyOp), 0);
        expect(calls.calls(FakeMetricsRemoteDataSource.eventsOp), 0);
        expect(find.byType(KezinTable<EventMetric>), findsNothing);
        expect(find.byType(KezinBanner), findsNothing);
      });
    });
  }
}
