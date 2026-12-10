// The fake servers live in another package's `src/`.

import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_analytics/features/metrics/data/datasources/fake_metrics_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../support/analytics_ui.dart';

String _eventId(int i) =>
    '00000000-0000-4000-8000-${(1000 + i).toString().padLeft(12, '0')}';

/// What each recording status of an event shows in the per-event tables
/// (BRQ-13 S8, A23, R14, AC18, AC19; BRQ-06 R6-R9). The seed holds, in the
/// default period, event 0 "pending", 4 "not recorded", 5 "recorded with 0
/// confirmations" and recorded events with confirmations.
void main() {
  for (final locale in matrixLocales) {
    group('event rows by recording status (${locale.languageCode})', () {
      final l10n = analyticsL10n(locale);

      testWidgets('an event with 0 confirmations shows n/a, never 0 %', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: metricsPath,
          locale: locale,
        );
        final attendance = semanticsContainer(l10n.metricsAttendanceTableLabel);
        final row = rowStartingWith(tester, attendance, _eventId(5), 8);
        expect(row[4], l10n.metricsRecordingRecorded);
        expect(row[5], '0', reason: 'participant records');
        expect(row[6], '0', reason: 'confirmations');
        expect(row[7], l10n.analyticsNotAvailable, reason: 'A23: n/a');
        expect(find.text(l10n.analyticsPercent(0)), findsNothing);
      });

      testWidgets('a "not recorded" event is listed with its status and '
          'without a rate', (tester) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: metricsPath,
          locale: locale,
        );
        final attendance = semanticsContainer(l10n.metricsAttendanceTableLabel);
        final fill = semanticsContainer(l10n.metricsFillTableLabel);
        final attendanceRow = rowStartingWith(
          tester,
          attendance,
          _eventId(4),
          8,
        );
        expect(attendanceRow[4], l10n.metricsRecordingNotRecorded);
        expect(attendanceRow.sublist(5), everyElement(l10n.analyticsNone));
        final fillRow = rowStartingWith(tester, fill, _eventId(4), 8);
        expect(fillRow[4], l10n.metricsRecordingNotRecorded);
        expect(fillRow[5], l10n.analyticsNone, reason: 'participants at start');
        expect(fillRow[7], l10n.analyticsNone, reason: 'no Fill Rate');
        expect(fillRow[7], isNot(l10n.analyticsNotAvailable));
      });

      testWidgets('an event not yet recorded shows its status and no rate', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: metricsPath,
          locale: locale,
        );
        final attendance = semanticsContainer(l10n.metricsAttendanceTableLabel);
        final fill = semanticsContainer(l10n.metricsFillTableLabel);
        final attendanceRow = rowStartingWith(
          tester,
          attendance,
          _eventId(0),
          8,
        );
        expect(attendanceRow[4], l10n.metricsRecordingPending);
        expect(attendanceRow.sublist(5), everyElement(l10n.analyticsNone));
        final fillRow = rowStartingWith(tester, fill, _eventId(0), 8);
        expect(fillRow[4], l10n.metricsRecordingPending);
        expect(fillRow[7], l10n.analyticsNone);
      });

      testWidgets('a recorded event shows the rates the server sent', (
        tester,
      ) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.admin,
          path: metricsPath,
          locale: locale,
        );
        final attendance = semanticsContainer(l10n.metricsAttendanceTableLabel);
        final fill = semanticsContainer(l10n.metricsFillTableLabel);
        final attendanceRow = rowStartingWith(
          tester,
          attendance,
          _eventId(1),
          8,
        );
        expect(attendanceRow[4], l10n.metricsRecordingRecorded);
        expect(
          attendanceRow[7],
          matches(
            RegExp(
              RegExp.escape(l10n.analyticsPercent(0)).replaceFirst('0', r'\d+'),
            ),
          ),
        );
        final fillRow = rowStartingWith(tester, fill, _eventId(1), 8);
        expect(
          fillRow[7],
          matches(
            RegExp(
              RegExp.escape(l10n.analyticsPercent(0)).replaceFirst('0', r'\d+'),
            ),
          ),
        );
      });

      testWidgets('the same rows show for a Moderator', (tester) async {
        await openAnalytics(
          tester,
          role: AdminStaffRole.moderator,
          path: metricsPath,
          locale: locale,
        );
        final attendance = semanticsContainer(l10n.metricsAttendanceTableLabel);
        expect(
          rowStartingWith(tester, attendance, _eventId(5), 8)[7],
          l10n.analyticsNotAvailable,
        );
        expect(
          rowStartingWith(tester, attendance, _eventId(4), 8)[4],
          l10n.metricsRecordingNotRecorded,
        );
      });
    });
  }

  group('only aggregates are shown (BRQ-13 R14, AC19)', () {
    for (final role in analyticsReaders) {
      testWidgets('${role.name}: the tables hold the allowed columns only', (
        tester,
      ) async {
        await openAnalytics(tester, role: role, path: metricsPath);
        final l10n = analyticsL10n(const Locale('en'));
        List<String> labels<T>() => [
          for (final column
              in tester
                  .widget<KezinTable<T>>(
                    find.byType(KezinTable<T>).first,
                  )
                  .columns)
            column.label,
        ];
        expect(labels<WeeklyMetric>(), [
          l10n.metricsColumnWeek,
          l10n.metricsColumnAttended,
        ]);
        final tables = tester
            .widgetList<KezinTable<EventMetric>>(
              find.byType(KezinTable<EventMetric>),
            )
            .toList();
        expect(tables, hasLength(2));
        // Event ID, type, category, start date, recording status and the
        // numbers of the formula: nothing else.
        expect(
          [for (final column in tables[0].columns) column.label],
          [
            l10n.metricsColumnEventId,
            l10n.metricsColumnType,
            l10n.metricsColumnCategory,
            l10n.metricsColumnStart,
            l10n.metricsColumnRecording,
            l10n.metricsColumnRecords,
            l10n.metricsColumnConfirmations,
            l10n.metricsColumnAttendanceRate,
          ],
        );
        expect(
          [for (final column in tables[1].columns) column.label],
          [
            l10n.metricsColumnEventId,
            l10n.metricsColumnType,
            l10n.metricsColumnCategory,
            l10n.metricsColumnStart,
            l10n.metricsColumnRecording,
            l10n.metricsColumnAtStart,
            l10n.metricsColumnCapacity,
            l10n.metricsColumnFillRate,
          ],
        );
      });

      testWidgets('${role.name}: no name, phone, user id or profile link', (
        tester,
      ) async {
        await openAnalytics(tester, role: role, path: metricsPath);
        final uuid = RegExp(
          '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}',
        );
        final strangers = RegExp(r'@|https?:|www\.|\+\d|\d{9,}|/profile');
        for (final text in allTexts(tester)) {
          final withoutEventIds = text.replaceAll(uuid, '');
          expect(
            strangers.hasMatch(withoutEventIds),
            isFalse,
            reason: '"$text" looks like a phone, an address or a link',
          );
        }
        final tables = find.byType(KezinTable<EventMetric>);
        // The event ID is plain text: no link, no row action to a profile.
        final l10n = analyticsL10n(const Locale('en'));
        final actions = find.descendant(
          of: tables,
          matching: find.byWidgetPredicate(
            (w) =>
                w is KezinButton &&
                w.semanticLabel != l10n.metricsExportEventsSemantics,
          ),
        );
        expect(actions, findsNothing);
        expect(
          find.descendant(of: tables, matching: find.byType(KezinIconButton)),
          findsNothing,
        );
        expect(
          allTexts(tester).where(uuid.hasMatch),
          isNotEmpty,
        );
      });
    }
  });

  group('CSV holds aggregates only (BRQ-13 R14, AC19)', () {
    // The CSV is the server's text handed to the browser; the screen adds
    // nothing. Pinned on what the fake server sends through the screen.
    test('the seeded server never puts a person in a row', () async {
      final fake = FakeMetricsRemoteDataSource.withClock(
        () => DateTime.utc(2026, 12),
        null,
      );
      final csv = await fake.exportCsv(
        block: AdminAnalyticsExportMetricsBlock.events,
        from: '2026-11-01',
        to: '2026-11-30',
      );
      final header = csv.split('\n').first.split(',');
      expect(
        header,
        isNot(contains(matches(RegExp('name|phone|user|profile')))),
      );
    });
  });
}
