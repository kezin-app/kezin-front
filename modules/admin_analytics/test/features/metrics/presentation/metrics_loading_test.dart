// The fake servers live in another package's `src/`.

import 'package:admin_analytics/src/common/domain/entities/analytics_csv.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_analytics/features/metrics/data/datasources/fake_metrics_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../support/analytics_ui.dart';

/// The action buttons of the metrics screen load on their own button
/// (CLAUDE.md, Design; BRQ-13 S8 step 5) and report the result as a
/// snackbar.
void main() {
  const failure = (statusCode: 500, errorCode: 'INTERNAL_ERROR');

  for (final locale in matrixLocales) {
    group('metrics screen actions (${locale.languageCode})', () {
      final l10n = analyticsL10n(locale);

      Finder button(String label) => find.byWidgetPredicate(
        (widget) => widget is KezinButton && widget.semanticLabel == label,
      );

      Future<MockCsvFileSaver> open(WidgetTester tester) async {
        late MockCsvFileSaver saver;
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: metricsPath,
          locale: locale,
          prepare: (_) async => saver = await useCapturingCsvSaver(),
        );
        return saver;
      }

      testWidgets('Export CSV of the weeks loads on its button', (
        tester,
      ) async {
        await open(tester);
        await expectActionLoadsOnItsButton(
          tester,
          button: button(l10n.metricsExportWeeklySemantics),
          operation: FakeMetricsRemoteDataSource.exportOp,
        );
      });

      testWidgets('Export CSV of the weeks fails back to normal', (
        tester,
      ) async {
        await open(tester);
        await expectActionLoadsOnItsButton(
          tester,
          button: button(l10n.metricsExportWeeklySemantics),
          operation: FakeMetricsRemoteDataSource.exportOp,
          failWith: failure,
        );
      });

      testWidgets('Export CSV of the events loads on its button', (
        tester,
      ) async {
        await open(tester);
        await tester.ensureVisible(button(l10n.metricsExportEventsSemantics));
        await expectActionLoadsOnItsButton(
          tester,
          button: button(l10n.metricsExportEventsSemantics),
          operation: FakeMetricsRemoteDataSource.exportOp,
        );
      });

      testWidgets('Export CSV of the events fails back to normal', (
        tester,
      ) async {
        await open(tester);
        await tester.ensureVisible(button(l10n.metricsExportEventsSemantics));
        await expectActionLoadsOnItsButton(
          tester,
          button: button(l10n.metricsExportEventsSemantics),
          operation: FakeMetricsRemoteDataSource.exportOp,
          failWith: failure,
        );
      });

      testWidgets('Refresh loads on its button', (tester) async {
        await open(tester);
        await expectActionLoadsOnItsButton(
          tester,
          button: find.widgetWithText(KezinButton, l10n.analyticsRefresh),
          operation: FakeMetricsRemoteDataSource.weeklyOp,
        );
      });

      testWidgets('Refresh fails back to normal', (tester) async {
        await open(tester);
        await expectActionLoadsOnItsButton(
          tester,
          button: find.widgetWithText(KezinButton, l10n.analyticsRefresh),
          operation: FakeMetricsRemoteDataSource.weeklyOp,
          failWith: failure,
        );
      });

      testWidgets('an export success is a snackbar and a file named for the '
          'block and period', (tester) async {
        final saver = await open(tester);
        await tester.tap(button(l10n.metricsExportWeeklySemantics));
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsExported), findsOneWidget);
        final saved =
            verify(() => saver.save(captureAny())).captured.single
                as AnalyticsCsv;
        expect(
          saved.fileName,
          matches(
            RegExp(
              r'^kezin-metrics-weekly-\d{4}-\d\d-\d\d_\d{4}-\d\d-\d\d\.csv$',
            ),
          ),
        );
        expect(
          saved.content.split('\n').first,
          'week_start,weekly_attended_participations',
        );
      });

      testWidgets('an export file of events holds aggregates only (AC19)', (
        tester,
      ) async {
        final saver = await open(tester);
        await tester.ensureVisible(button(l10n.metricsExportEventsSemantics));
        await tester.tap(button(l10n.metricsExportEventsSemantics));
        await settleAdmin(tester);
        final saved =
            verify(() => saver.save(captureAny())).captured.single
                as AnalyticsCsv;
        final header = saved.content.split('\n').first.split(',');
        expect(header.first, 'event_id');
        for (final column in header) {
          expect(
            column,
            isNot(matches(RegExp('name|phone|user|profile|link'))),
          );
        }
      });

      testWidgets('an export failure is an error snackbar', (tester) async {
        await open(tester);
        FakeCallControl.instance.failNext(FakeMetricsRemoteDataSource.exportOp);
        await tester.tap(button(l10n.metricsExportWeeklySemantics));
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsExportFailed), findsOneWidget);
        expect(find.text(l10n.analyticsExported), findsNothing);
      });

      testWidgets('an export refused by the server says so (403)', (
        tester,
      ) async {
        await open(tester);
        FakeCallControl.instance.failNext(
          FakeMetricsRemoteDataSource.exportOp,
          statusCode: 403,
          errorCode: 'FORBIDDEN',
        );
        await tester.ensureVisible(button(l10n.metricsExportEventsSemantics));
        await tester.tap(button(l10n.metricsExportEventsSemantics));
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsExportForbidden), findsOneWidget);
      });

      testWidgets('an export with an invalid period says so', (tester) async {
        await open(tester);
        FakeCallControl.instance.failNext(
          FakeMetricsRemoteDataSource.exportOp,
          statusCode: 422,
          errorCode: 'ANALYTICS_RANGE_INVALID',
        );
        await tester.tap(button(l10n.metricsExportWeeklySemantics));
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsErrorRange), findsOneWidget);
      });

      testWidgets('a Moderator never has an export to tap', (tester) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.moderator,
          path: metricsPath,
          locale: locale,
        );
        expect(button(l10n.metricsExportWeeklySemantics), findsNothing);
        expect(button(l10n.metricsExportEventsSemantics), findsNothing);
        expect(
          FakeCallControl.instance.calls(FakeMetricsRemoteDataSource.exportOp),
          0,
        );
      });
    });
  }
}
