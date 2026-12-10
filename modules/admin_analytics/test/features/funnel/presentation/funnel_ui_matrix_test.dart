// The fake servers live in another package's `src/`.

import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/features/funnel/domain/entities/funnel.dart';
import 'package:admin_analytics/src/features/funnel/presentation/blocs/counters/counters_bloc.dart';
import 'package:admin_analytics/src/features/funnel/presentation/blocs/funnel/funnel_bloc.dart';
import 'package:admin_analytics/src/features/funnel/presentation/widgets/funnel_view.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_analytics/features/funnel/data/datasources/fake_funnel_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../support/analytics_ui.dart';

final _emptyPeriod = AnalyticsPeriod(
  from: DateTime(2031),
  to: DateTime(2031, 1, 28),
);

/// The funnel and the daily counters at `/home/metrics/funnel` (BRQ-14 S4,
/// R13; BRQ-13 4.2, R14; decisions 206-1 and 206-4): who sees them, that
/// they hold counts of events and never a person, and their states.
void main() {
  for (final locale in matrixLocales) {
    group('funnel screen by role (${locale.languageCode})', () {
      final l10n = analyticsL10n(locale);

      final rules = <ShownWhen<AdminStaffRole>>[
        ShownWhen(
          'funnel by day table',
          brq: 'BRQ-14 S4 step 1, decision 206-4',
          when: analyticsReaders,
          finder: () => find.byType(KezinTable<FunnelDay>),
        ),
        ShownWhen(
          'daily counters table',
          brq: 'BRQ-14 S4 step 3, decision 206-4',
          when: analyticsReaders,
          finder: () => find.byType(KezinTable<Counter>),
        ),
        ShownWhen(
          'the note "Counters, not people"',
          brq: 'BRQ-14 R13, decision 206-4',
          when: analyticsReaders,
          finder: () => find.text(l10n.funnelNoteTitle),
        ),
        ShownWhen(
          'period field',
          brq: 'BRQ-14 S4 step 1',
          when: analyticsReaders,
          finder: () => find.byType(KezinDateRangeField),
        ),
        ShownWhen(
          'platform, category and event type filters',
          brq: 'BRQ-14 S4 step 2, decision 206-4',
          when: analyticsReaders,
          finder: () => find.text(l10n.analyticsFilterEventType),
        ),
        ShownWhen(
          'tab Metrics',
          brq: 'decision 206-1 (tabs)',
          when: analyticsReaders,
          finder: () => find.text(l10n.analyticsTabMetrics),
        ),
        ShownWhen(
          'tab Funnel',
          brq: 'decision 206-1 (tabs)',
          when: analyticsReaders,
          finder: () => find.text(l10n.analyticsTabFunnel),
        ),
        ShownWhen(
          'tab Users from Kazakhstan',
          brq: 'BRQ-13 S4, decision 206-3',
          when: analyticsAdmins,
          finder: () => find.text(l10n.analyticsTabUserCounts),
        ),
        ShownWhen(
          'a CSV export (no BRQ asks for one)',
          brq: 'decision 206-4',
          when: const {},
          finder: () => find.text(l10n.metricsExportCsv),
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
            path: funnelPath,
            locale: locale,
          );
          expect(find.byType(FunnelView), findsOneWidget);
          expectShownWhen(rules, role);
        });
      }

      testWidgets('Support makes no request', (tester) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.support,
          path: funnelPath,
          locale: locale,
        );
        expect(
          FakeCallControl.instance.calls(FakeFunnelRemoteDataSource.funnelOp),
          0,
        );
        expect(
          FakeCallControl.instance.calls(FakeFunnelRemoteDataSource.countersOp),
          0,
        );
      });

      testWidgets('the four steps are shown for the period', (tester) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.moderator,
          path: funnelPath,
          locale: locale,
        );
        for (final step in [
          l10n.funnelStepView,
          l10n.funnelStepJoin,
          l10n.funnelStepConfirm,
          l10n.funnelStepAttend,
        ]) {
          expect(find.text(step), findsWidgets);
        }
        expect(find.text(l10n.funnelTotalsTitle), findsOneWidget);
      });
    });

    group('funnel screen states (${locale.languageCode})', () {
      final l10n = analyticsL10n(locale);

      testWidgets('a period with no counters shows both empty states', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: funnelPath,
          locale: locale,
        );
        final funnel = blocOf<FunnelBloc>(tester, FunnelView);
        final counters = blocOf<CountersBloc>(tester, FunnelView);
        funnel.add(FunnelPeriodChangedEvent(_emptyPeriod));
        counters.add(CountersPeriodChangedEvent(_emptyPeriod));
        await settleAdmin(tester);
        // The funnel and the counters say the same words in their own tables.
        expect(l10n.funnelEmptyTitle, l10n.countersEmptyTitle);
        expect(find.text(l10n.funnelEmptyTitle), findsNWidgets(2));
        expect(find.text(l10n.funnelTotalsTitle), findsNothing);
      });

      testWidgets('a period over 400 days is refused with its message', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: funnelPath,
          locale: locale,
        );
        blocOf<FunnelBloc>(tester, FunnelView).add(
          FunnelPeriodChangedEvent(
            AnalyticsPeriod(from: DateTime(2025), to: DateTime(2026, 12)),
          ),
        );
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsErrorRange), findsOneWidget);
        expect(find.byType(KezinTable<FunnelDay>), findsNothing);
        expect(find.text(l10n.funnelTotalsTitle), findsNothing);
      });

      testWidgets('an error on first load offers a retry that loads', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: funnelPath,
          locale: locale,
          prepare: (_) async => FakeCallControl.instance.failNext(
            FakeFunnelRemoteDataSource.funnelOp,
          ),
        );
        expect(find.text(l10n.analyticsErrorTitle), findsOneWidget);
        expect(find.text(l10n.funnelTotalsTitle), findsNothing);
        await tester.tap(find.text(l10n.analyticsRetry));
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsErrorTitle), findsNothing);
        expect(find.text(l10n.funnelTotalsTitle), findsOneWidget);
      });

      testWidgets('a failed reload keeps the figures and offers a retry', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: funnelPath,
          locale: locale,
        );
        FakeCallControl.instance.failNext(FakeFunnelRemoteDataSource.funnelOp);
        await tester.tap(find.text(l10n.analyticsRefresh));
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsErrorTitle), findsOneWidget);
        expect(find.text(l10n.funnelTotalsTitle), findsOneWidget);
        expect(find.byType(KezinTable<FunnelDay>), findsOneWidget);
      });

      testWidgets('the counters table has its own error with a retry', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: funnelPath,
          locale: locale,
          prepare: (_) async => FakeCallControl.instance.failNext(
            FakeFunnelRemoteDataSource.countersOp,
          ),
        );
        expect(find.text(l10n.analyticsRetry), findsOneWidget);
        expect(find.text(l10n.funnelTotalsTitle), findsOneWidget);
        await tester.ensureVisible(find.text(l10n.analyticsRetry));
        await tester.pump();
        await tester.tap(find.text(l10n.analyticsRetry));
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsRetry), findsNothing);
      });

      testWidgets('a 403 from the server is the not-available state', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: funnelPath,
          locale: locale,
          prepare: (_) async => FakeCallControl.instance.failNext(
            FakeFunnelRemoteDataSource.funnelOp,
            statusCode: 403,
            errorCode: 'FORBIDDEN',
          ),
        );
        expect(find.byType(AdminNotAvailableState), findsOneWidget);
        expect(find.byType(KezinTable<FunnelDay>), findsNothing);
      });

      testWidgets('Refresh loads on its button', (tester) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: funnelPath,
          locale: locale,
        );
        await expectActionLoadsOnItsButton(
          tester,
          button: find.widgetWithText(KezinButton, l10n.analyticsRefresh),
          operation: FakeFunnelRemoteDataSource.funnelOp,
        );
      });
    });
  }

  group('only counts, never people (BRQ-14 R13, BRQ-13 R14)', () {
    for (final role in analyticsReaders) {
      testWidgets('${role.name}: the tables hold the allowed columns only', (
        tester,
      ) async {
        await openAnalytics(tester, role: role, path: funnelPath);
        final l10n = analyticsL10n(const Locale('en'));
        expect(
          [
            for (final column
                in tester
                    .widget<KezinTable<Counter>>(
                      find.byType(KezinTable<Counter>),
                    )
                    .columns)
              column.label,
          ],
          [
            l10n.analyticsColumnDay,
            l10n.countersColumnName,
            l10n.countersColumnPlatform,
            l10n.countersColumnAppVersion,
            l10n.countersColumnScreen,
            l10n.countersColumnCategory,
            l10n.countersColumnEventType,
            l10n.countersColumnCount,
          ],
        );
        expect(
          [
            for (final column
                in tester
                    .widget<KezinTable<FunnelDay>>(
                      find.byType(KezinTable<FunnelDay>),
                    )
                    .columns)
              column.label,
          ],
          [
            l10n.analyticsColumnDay,
            l10n.funnelStepView,
            l10n.funnelStepJoin,
            l10n.funnelStepConfirm,
            l10n.funnelStepAttend,
          ],
        );
        final strangers = RegExp(r'@|https?:|www\.|\+\d|/profile');
        for (final text in allTexts(tester)) {
          expect(
            strangers.hasMatch(text),
            isFalse,
            reason: '"$text" looks like a phone, an address or a link',
          );
        }
        expect(
          find.descendant(
            of: find.byType(KezinTable<Counter>),
            matching: find.byType(KezinButton),
          ),
          findsNothing,
        );
      });
    }
  });
}
