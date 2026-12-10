// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_analytics/src/features/user_counts/data/datasources/user_counts_remote_data_source.dart';
import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_analytics/common/data/fakes/fake_analytics_server.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the users-from-Kazakhstan operations until the
/// analytics backend serves them. It plays the server: 220 days of counts as
/// the 00:15 Almaty job writes them, the average of the last calendar month
/// and the average over the last 6 complete months, the 80 000 early-warning
/// state worked out here (the client shows it as returned) and the CSV with
/// the columns `date,count` only. It refuses a range over 400 days
/// (`ANALYTICS_RANGE_INVALID`) and every role but an Admin (BRQ-13 S4, A13,
/// R9, AC10).
class FakeUserCountsRemoteDataSource implements UserCountsRemoteDataSource {
  FakeUserCountsRemoteDataSource(AdminStaffSessionContract session)
    : this.withClock(
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 300),
      );

  @visibleForTesting
  FakeUserCountsRemoteDataSource.withClock(
    this._now,
    this._session, {
    this.delay = Duration.zero,
    this.baseCount = 58000,
  });

  final DateTime Function() _now;
  final AdminStaffSessionContract? _session;
  final Duration delay;

  /// The count of the oldest seeded day; the seed grows from it. A test
  /// raises it to cross the early-warning threshold.
  final int baseCount;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const summaryOp = 'user_counts.summary';
  static const listOp = 'user_counts.list';
  static const exportOp = 'user_counts.export';

  static const _summaryPath = '/v1/admin/analytics/kz-user-counts/summary';
  static const _listPath = '/v1/admin/analytics/kz-user-counts';
  static const _exportPath = '/v1/admin/analytics/kz-user-counts/export';

  /// How many days back the seed reaches.
  static const seededDays = 220;

  /// The early-warning threshold of average daily users (A13).
  static const threshold = 80000;

  static const methodVersion = 'kz-v1';

  /// One count per day, newest first, up to yesterday: the job of a day runs
  /// at 00:15 of the next one.
  List<({DateTime date, int count})> _counts() {
    final today = FakeAnalyticsServer.almatyDate(_now());
    return [
      for (var d = 1; d <= seededDays; d++)
        (
          date: DateTime.utc(today.year, today.month, today.day - d),
          count: baseCount + (seededDays - d) * 30 + (d * 37) % 900,
        ),
    ];
  }

  @override
  Future<AdminAnalyticsKzUserCountSummaryResponse> getSummary() async {
    await _wait(summaryOp);
    FakeAnalyticsServer.requireRole(
      _session,
      _summaryPath,
      FakeAnalyticsServer.admins,
    );
    final counts = _counts();
    final today = FakeAnalyticsServer.almatyDate(_now());
    final lastMonthStart = DateTime.utc(today.year, today.month - 1);
    final thisMonthStart = DateTime.utc(today.year, today.month);
    double monthAverage(DateTime start) {
      final end = DateTime.utc(start.year, start.month + 1);
      final days = [
        for (final c in counts)
          if (!c.date.isBefore(start) && c.date.isBefore(end)) c.count,
      ];
      return days.isEmpty ? 0 : days.reduce((a, b) => a + b) / days.length;
    }

    final monthly = [
      for (var m = 1; m <= 6; m++)
        monthAverage(
          DateTime.utc(thisMonthStart.year, thisMonthStart.month - m),
        ),
    ];
    final averageDaily = monthAverage(lastMonthStart);
    final latest = counts.first;
    final rolling =
        counts.take(30).map((c) => c.count).reduce((a, b) => a + b) / 30;
    return AdminAnalyticsKzUserCountSummaryResponse(
      lastMonth:
          '${lastMonthStart.year.toString().padLeft(4, '0')}-'
          '${lastMonthStart.month.toString().padLeft(2, '0')}',
      averageDailyLastMonth: averageDaily.round(),
      averageMonthlyLast6Months:
          (monthly.reduce((a, b) => a + b) / monthly.length * 1.8).round(),
      monthsIncluded: monthly.length,
      latestDay: _date(latest.date),
      latestCount: latest.count,
      rolling30DayAverage: rolling.round(),
      alertThreshold:
          AdminAnalyticsKzUserCountSummaryResponseAlertThreshold.field80000,
      thresholdExceeded: averageDaily > threshold,
      guestEstimate: AdminAnalyticsGuestEstimate(
        averageDailyLastMonth: (averageDaily * 0.18).round(),
        isEstimate: AdminAnalyticsGuestEstimateIsEstimate.true2,
        basis: 'distinct devices of guests per day',
      ),
      methodVersion: methodVersion,
    );
  }

  List<({DateTime date, int count})> _inRange(
    String path,
    String from,
    String to,
  ) {
    final range = FakeAnalyticsServer.range(path, from, to);
    return [
      for (final c in _counts())
        if (!c.date.isBefore(range.from) && !c.date.isAfter(range.to)) c,
    ];
  }

  @override
  Future<AdminAnalyticsKzDailyCountPageResponse> listDailyCounts({
    required String from,
    required String to,
    required int pageNumber,
    required int limit,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
  }) async {
    await _wait(listOp);
    FakeAnalyticsServer.requireRole(
      _session,
      _listPath,
      FakeAnalyticsServer.admins,
    );
    final rows = _inRange(_listPath, from, to);
    if (sortingMethod == AdminUsersListAccountDeletionsSortingMethod.asc) {
      rows.sort((a, b) => a.date.compareTo(b.date));
    }
    final pages = rows.isEmpty ? 1 : (rows.length / limit).ceil();
    final page = pageNumber.clamp(1, pages);
    return AdminAnalyticsKzDailyCountPageResponse(
      items: [
        for (final c in rows.skip((page - 1) * limit).take(limit))
          AdminAnalyticsKzDailyCount(
            day: _date(c.date),
            count: c.count,
            methodVersion: methodVersion,
            computedAt: DateTime.utc(
              c.date.year,
              c.date.month,
              c.date.day + 1,
            ).subtract(const Duration(hours: 4, minutes: 45)),
          ),
      ],
      pagination: PaginationMeta(
        page: page,
        limit: limit,
        totalItems: rows.length,
        totalPages: pages,
        hasNext: page < pages,
        hasPrevious: page > 1,
      ),
    );
  }

  @override
  Future<String> exportCsv({required String from, required String to}) async {
    await _wait(exportOp);
    FakeAnalyticsServer.requireRole(
      _session,
      _exportPath,
      FakeAnalyticsServer.admins,
    );
    final rows = _inRange(_exportPath, from, to)
      ..sort((a, b) => a.date.compareTo(b.date));
    return [
      'date,count',
      for (final c in rows) '${_date(c.date)},${c.count}',
    ].join('\n');
  }

  Future<void> _wait(String operation) async {
    await FakeCallControl.instance.enter(operation);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  static String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
