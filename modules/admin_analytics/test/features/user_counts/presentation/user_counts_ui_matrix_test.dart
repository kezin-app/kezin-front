// The fake servers live in another package's `src/`.

import 'package:admin_analytics/src/common/domain/entities/analytics_csv.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/features/user_counts/data/datasources/user_counts_remote_data_source.dart';
import 'package:admin_analytics/src/features/user_counts/domain/entities/kz_user_count_summary.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/blocs/daily_counts/kz_daily_counts_bloc.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/widgets/user_counts_view.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_analytics/features/user_counts/data/datasources/fake_user_counts_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../support/analytics_ui.dart';

final _emptyPeriod = AnalyticsPeriod(
  from: DateTime(2031),
  to: DateTime(2031, 1, 28),
);

/// Makes the seeded server count more than 80 000 average daily users.
Future<void> _aboveThreshold(AdminFakeEnvironment env) async {
  await sl.unregister<UserCountsRemoteDataSource>();
  sl.registerLazySingleton<UserCountsRemoteDataSource>(
    () => FakeUserCountsRemoteDataSource.withClock(
      DateTime.now,
      env.session,
      delay: const Duration(milliseconds: 300),
      baseCount: 90000,
    ),
  );
}

/// The users from Kazakhstan at `/home/metrics/users` (BRQ-13 S4, A13, R9,
/// R11, AC10; decision 206-3): Admin and super admin only; a Moderator and
/// Support see "not available" at the address and cause no request.
void main() {
  const failure = (statusCode: 500, errorCode: 'INTERNAL_ERROR');

  for (final locale in matrixLocales) {
    group('users from Kazakhstan by role (${locale.languageCode})', () {
      final l10n = analyticsL10n(locale);

      final rules = <ShownWhen<AdminStaffRole>>[
        ShownWhen(
          'summary: average daily and monthly users',
          brq: 'BRQ-13 S4 step 2, AC10',
          when: analyticsAdmins,
          finder: () => find.text(l10n.userCountsSummaryTitle),
        ),
        ShownWhen(
          'guests labelled as an estimate',
          brq: 'BRQ-13 R9',
          when: analyticsAdmins,
          finder: () => findTextLike(l10n.userCountsGuestsValue),
        ),
        ShownWhen(
          'daily counts table',
          brq: 'BRQ-13 S4 step 1',
          when: analyticsAdmins,
          finder: () => find.byType(KezinTable<KzDailyCount>),
        ),
        ShownWhen(
          'Export CSV',
          brq: 'BRQ-13 S4 step 3, 4.2 (export is Admin only)',
          when: analyticsAdmins,
          finder: () => find.byWidgetPredicate(
            (w) =>
                w is KezinButton &&
                w.semanticLabel == l10n.userCountsExportSemantics,
          ),
        ),
        ShownWhen(
          'tab Users from Kazakhstan',
          brq: 'decision 206-3 (who sees the tab)',
          when: analyticsAdmins,
          finder: () => find.text(l10n.analyticsTabUserCounts),
        ),
        ShownWhen(
          'tab Metrics',
          brq: 'decision 206-1 (tabs)',
          when: analyticsAdmins,
          finder: () => find.text(l10n.analyticsTabMetrics),
        ),
        ShownWhen(
          'Not available for your role state',
          brq: 'decision 206-3 (a Moderator at the address), BRQ-13 R11',
          when: const {AdminStaffRole.moderator, AdminStaffRole.support},
          finder: () => find.byType(AdminNotAvailableState),
        ),
      ];

      for (final role in AdminStaffRole.values) {
        testWidgets('${role.name} sees what its role allows', (tester) async {
          await openAnalytics(
            tester,
            role: role,
            path: userCountsPath,
            locale: locale,
          );
          expect(find.byType(UserCountsView), findsOneWidget);
          expectShownWhen(rules, role);
        });
      }

      for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
        testWidgets('${role.name} causes no request', (tester) async {
          await openAnalytics(
            tester,
            role: role,
            path: userCountsPath,
            locale: locale,
          );
          final calls = FakeCallControl.instance;
          expect(calls.calls(FakeUserCountsRemoteDataSource.summaryOp), 0);
          expect(calls.calls(FakeUserCountsRemoteDataSource.listOp), 0);
          expect(find.byType(KezinBanner), findsNothing);
        });
      }
    });

    group('early warning and estimates (${locale.languageCode})', () {
      final l10n = analyticsL10n(locale);

      for (final role in analyticsAdmins) {
        testWidgets('${role.name}: no warning below 80 000', (tester) async {
          await openAnalytics(
            tester,
            role: role,
            path: userCountsPath,
            locale: locale,
          );
          expect(find.text(l10n.userCountsWarningTitle), findsNothing);
        });

        testWidgets('${role.name}: the server says above 80 000 and the '
            'warning shows (A13)', (tester) async {
          await openAnalytics(
            tester,
            role: role,
            path: userCountsPath,
            locale: locale,
            prepare: _aboveThreshold,
          );
          expect(find.text(l10n.userCountsWarningTitle), findsOneWidget);
          expect(findTextLike(l10n.userCountsWarningMessage), findsOneWidget);
          final message = tester
              .widget<Text>(findTextLike(l10n.userCountsWarningMessage))
              .data;
          expect(
            message ?? '',
            contains(RegExp(r'80\D?000')),
            reason:
                'the threshold comes from the server and is written '
                'with the digit grouping of the language',
          );
        });
      }

      testWidgets('the monthly average names the months the server counted', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: userCountsPath,
          locale: locale,
        );
        expect(
          findTextLike((v) => l10n.userCountsAverageMonthly(6)),
          findsOneWidget,
        );
        expect(findTextLike(l10n.userCountsAverageDaily), findsOneWidget);
      });
    });

    group('users from Kazakhstan states (${locale.languageCode})', () {
      final l10n = analyticsL10n(locale);

      testWidgets('a period with no counts shows the empty state', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: userCountsPath,
          locale: locale,
        );
        blocOf<KzDailyCountsBloc>(
          tester,
          UserCountsView,
        ).add(KzDailyCountsPeriodChangedEvent(_emptyPeriod));
        await settleAdmin(tester);
        expect(find.text(l10n.userCountsEmptyTitle), findsOneWidget);
      });

      testWidgets('a period over 400 days is refused with its message', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: userCountsPath,
          locale: locale,
        );
        blocOf<KzDailyCountsBloc>(tester, UserCountsView).add(
          KzDailyCountsPeriodChangedEvent(
            AnalyticsPeriod(from: DateTime(2025), to: DateTime(2026, 12)),
          ),
        );
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsErrorRange), findsOneWidget);
      });

      testWidgets('an error on first load offers a retry that loads', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: userCountsPath,
          locale: locale,
          prepare: (_) async => FakeCallControl.instance.failNext(
            FakeUserCountsRemoteDataSource.summaryOp,
          ),
        );
        expect(find.text(l10n.analyticsErrorTitle), findsOneWidget);
        expect(find.text(l10n.userCountsSummaryTitle), findsNothing);
        await tester.tap(find.text(l10n.analyticsRetry));
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsErrorTitle), findsNothing);
        expect(find.text(l10n.userCountsSummaryTitle), findsOneWidget);
      });

      testWidgets('a failed reload keeps the summary and offers a retry', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: userCountsPath,
          locale: locale,
        );
        FakeCallControl.instance.failNext(
          FakeUserCountsRemoteDataSource.summaryOp,
        );
        await tester.tap(find.text(l10n.analyticsRefresh));
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsErrorTitle), findsOneWidget);
        expect(find.text(l10n.userCountsSummaryTitle), findsOneWidget);
      });

      testWidgets('the daily table has its own error with a retry', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: userCountsPath,
          locale: locale,
          prepare: (_) async => FakeCallControl.instance.failNext(
            FakeUserCountsRemoteDataSource.listOp,
          ),
        );
        expect(find.text(l10n.userCountsSummaryTitle), findsOneWidget);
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
          path: userCountsPath,
          locale: locale,
          prepare: (_) async => FakeCallControl.instance.failNext(
            FakeUserCountsRemoteDataSource.summaryOp,
            statusCode: 403,
            errorCode: 'FORBIDDEN',
          ),
        );
        expect(find.byType(AdminNotAvailableState), findsOneWidget);
        expect(find.byType(KezinTable<KzDailyCount>), findsNothing);
      });
    });

    group('users from Kazakhstan actions (${locale.languageCode})', () {
      final l10n = analyticsL10n(locale);

      Finder exportButton() => find.byWidgetPredicate(
        (w) =>
            w is KezinButton &&
            w.semanticLabel == l10n.userCountsExportSemantics,
      );

      Future<MockCsvFileSaver> open(WidgetTester tester) async {
        late MockCsvFileSaver saver;
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: userCountsPath,
          locale: locale,
          prepare: (_) async => saver = await useCapturingCsvSaver(),
        );
        return saver;
      }

      testWidgets('Export CSV loads on its button', (tester) async {
        await open(tester);
        await tester.ensureVisible(exportButton());
        await tester.pump();
        await expectActionLoadsOnItsButton(
          tester,
          button: exportButton(),
          operation: FakeUserCountsRemoteDataSource.exportOp,
        );
      });

      testWidgets('Export CSV fails back to normal', (tester) async {
        await open(tester);
        await tester.ensureVisible(exportButton());
        await tester.pump();
        await expectActionLoadsOnItsButton(
          tester,
          button: exportButton(),
          operation: FakeUserCountsRemoteDataSource.exportOp,
          failWith: failure,
        );
      });

      testWidgets('Refresh loads on its button', (tester) async {
        await open(tester);
        await expectActionLoadsOnItsButton(
          tester,
          button: find.widgetWithText(KezinButton, l10n.analyticsRefresh),
          operation: FakeUserCountsRemoteDataSource.summaryOp,
        );
      });

      testWidgets('Refresh fails back to normal', (tester) async {
        await open(tester);
        await expectActionLoadsOnItsButton(
          tester,
          button: find.widgetWithText(KezinButton, l10n.analyticsRefresh),
          operation: FakeUserCountsRemoteDataSource.summaryOp,
          failWith: failure,
        );
      });

      testWidgets('the CSV holds dates and counts only (AC10)', (tester) async {
        final saver = await open(tester);
        await tester.ensureVisible(exportButton());
        await tester.pump();
        await tester.tap(exportButton());
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsExported), findsOneWidget);
        final saved =
            verify(() => saver.save(captureAny())).captured.single
                as AnalyticsCsv;
        expect(
          saved.fileName,
          matches(
            RegExp(
              r'^kezin-users-kazakhstan-\d{4}-\d\d-\d\d_\d{4}-\d\d-\d\d\.csv$',
            ),
          ),
        );
        final lines = saved.content.split('\n');
        expect(lines.first, 'date,count');
        for (final line in lines.skip(1)) {
          expect(line, matches(RegExp(r'^\d{4}-\d\d-\d\d,\d+$')));
        }
      });

      testWidgets('an export failure is an error snackbar', (tester) async {
        await open(tester);
        FakeCallControl.instance.failNext(
          FakeUserCountsRemoteDataSource.exportOp,
        );
        await tester.ensureVisible(exportButton());
        await tester.pump();
        await tester.tap(exportButton());
        await settleAdmin(tester);
        expect(find.text(l10n.analyticsExportFailed), findsOneWidget);
      });

      testWidgets('the daily table holds dates and counts only', (
        tester,
      ) async {
        await open(tester);
        final table = tester.widget<KezinTable<KzDailyCount>>(
          find.byType(KezinTable<KzDailyCount>),
        );
        expect(
          [for (final c in table.columns) c.label],
          [
            l10n.analyticsColumnDay,
            l10n.userCountsColumnCount,
          ],
        );
      });
    });
  }
}
