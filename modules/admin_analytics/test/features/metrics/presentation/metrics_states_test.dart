// The fake servers live in another package's `src/`.

import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_analytics/src/features/metrics/presentation/blocs/metrics/metrics_bloc.dart';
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

String _eventId(int i) =>
    '00000000-0000-4000-8000-${(1000 + i).toString().padLeft(12, '0')}';

final _emptyPeriod = AnalyticsPeriod(
  from: DateTime(2031),
  to: DateTime(2031, 1, 28),
);

/// The states of the metrics screen (BRQ-13 S8, A23, 4.6, R11): first load,
/// empty period, period validation, error with retry, a failed reload that
/// keeps the figures, and the role the server refuses.
/// The announcement of a table that loads its first rows (the skeleton).
Finder tableLoading(Locale locale) {
  final label = lookupDesignSystemLocalizations(locale).tableLoading;
  return find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.label == label,
  );
}

void main() {
  for (final locale in matrixLocales) {
    group('metrics screen states (${locale.languageCode})', () {
      final l10n = analyticsL10n(locale);

      testWidgets('first load shows skeleton rows and no figures', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: metricsPath,
          locale: locale,
          settle: false,
          prepare: (_) async => FakeCallControl.instance.hold(
            FakeMetricsRemoteDataSource.weeklyOp,
          ),
        );
        await settleAdmin(tester);
        expect(tableLoading(locale), findsWidgets);
        expect(find.text(_eventId(1)), findsNothing);
        FakeCallControl.instance.release(FakeMetricsRemoteDataSource.weeklyOp);
        await settleAdmin(tester);
        expect(tableLoading(locale), findsNothing);
        expect(find.text(_eventId(1)), findsWidgets);
      });

      testWidgets('a period with no events shows the empty state (A23)', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: metricsPath,
          locale: locale,
        );
        blocOf<MetricsBloc>(
          tester,
          MetricsView,
        ).add(MetricsPeriodChangedEvent(_emptyPeriod));
        await settleAdmin(tester);
        expect(find.text(l10n.metricsWeeklyEmptyTitle), findsOneWidget);
        // One empty state for each per-event table.
        expect(find.text(l10n.metricsEventsEmptyTitle), findsNWidgets(2));
        expect(find.byType(KezinBanner), findsNothing);
        expect(find.text(_eventId(1)), findsNothing);
        expect(findTextLike(l10n.metricsLastRecalculated), findsNothing);
      });

      testWidgets('a period over 400 days is refused with its message', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: metricsPath,
          locale: locale,
        );
        blocOf<MetricsBloc>(tester, MetricsView).add(
          MetricsPeriodChangedEvent(
            AnalyticsPeriod(from: DateTime(2025), to: DateTime(2026, 12)),
          ),
        );
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsErrorTitle), findsOneWidget);
        expect(find.text(l10n.analyticsErrorRange), findsOneWidget);
        expect(find.byType(KezinTable<EventMetric>), findsNothing);
        expect(find.byType(KezinTable<WeeklyMetric>), findsNothing);
      });

      testWidgets('a period that starts after it ends sends no request', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: metricsPath,
          locale: locale,
        );
        final calls = FakeCallControl.instance;
        final before = calls.calls(FakeMetricsRemoteDataSource.weeklyOp);
        blocOf<MetricsBloc>(tester, MetricsView).add(
          MetricsPeriodChangedEvent(
            AnalyticsPeriod(from: DateTime(2026, 12), to: DateTime(2026, 11)),
          ),
        );
        await settleAdmin(tester);
        expect(calls.calls(FakeMetricsRemoteDataSource.weeklyOp), before);
        expect(find.text(l10n.analyticsErrorRange), findsOneWidget);
      });

      testWidgets('an error on first load offers a retry that loads', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: metricsPath,
          locale: locale,
          prepare: (_) async => FakeCallControl.instance.failNext(
            FakeMetricsRemoteDataSource.weeklyOp,
          ),
        );
        expect(find.text(l10n.analyticsErrorTitle), findsOneWidget);
        expect(find.byType(KezinTable<EventMetric>), findsNothing);
        await tester.tap(find.text(l10n.analyticsRetry));
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsErrorTitle), findsNothing);
        expect(find.text(_eventId(1)), findsWidgets);
      });

      testWidgets('a failed reload keeps the figures and offers a retry', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: metricsPath,
          locale: locale,
        );
        FakeCallControl.instance.failNext(FakeMetricsRemoteDataSource.weeklyOp);
        await tester.tap(find.text(l10n.analyticsRefresh));
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsErrorTitle), findsOneWidget);
        expect(find.text(l10n.analyticsRetry), findsOneWidget);
        expect(
          find.text(_eventId(1)),
          findsWidgets,
          reason: 'the figures already on screen stay',
        );
        expect(find.byType(KezinTable<WeeklyMetric>), findsOneWidget);
        await tester.tap(find.text(l10n.analyticsRetry));
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsErrorTitle), findsNothing);
      });

      testWidgets('a 403 from the server is the not-available state', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: metricsPath,
          locale: locale,
          prepare: (_) async => FakeCallControl.instance.failNext(
            FakeMetricsRemoteDataSource.weeklyOp,
            statusCode: 403,
            errorCode: 'FORBIDDEN',
          ),
        );
        expect(find.byType(AdminNotAvailableState), findsOneWidget);
        expect(find.byType(KezinTable<EventMetric>), findsNothing);
        expect(find.byType(KezinBanner), findsNothing);
      });
    });
  }
}
