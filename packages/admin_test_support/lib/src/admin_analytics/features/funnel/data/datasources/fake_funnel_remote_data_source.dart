// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_analytics/src/features/funnel/data/datasources/funnel_remote_data_source.dart';
import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_analytics/common/data/datasources/fake_analytics_category_remote_data_source.dart';
import 'package:admin_test_support/src/admin_analytics/common/data/fakes/fake_analytics_server.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the funnel operations until the analytics backend
/// serves them. It plays the server: 120 days of anonymous daily counters
/// (no user, device or session identifier exists in them), summed into the
/// funnel with the platform, category and event type filters, and listed
/// sorted and paged; it refuses a range over 400 days
/// (`ANALYTICS_RANGE_INVALID`), a sort key that is not `day` or `count`
/// (`INVALID_SORT_KEY`) and Support (BRQ-14 S4, R13; BRQ-13 R14).
class FakeFunnelRemoteDataSource implements FunnelRemoteDataSource {
  FakeFunnelRemoteDataSource(AdminStaffSessionContract session)
    : this.withClock(
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 300),
      );

  @visibleForTesting
  FakeFunnelRemoteDataSource.withClock(
    this._now,
    this._session, {
    this.delay = Duration.zero,
  });

  final DateTime Function() _now;
  final AdminStaffSessionContract? _session;
  final Duration delay;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const funnelOp = 'funnel.get';
  static const countersOp = 'funnel.counters';

  static const _funnelPath = '/v1/admin/analytics/funnel';
  static const _countersPath = '/v1/admin/analytics/counters';

  /// How many days back the seed reaches.
  static const seededDays = 120;

  static const _funnelNames = [
    AdminAnalyticsCounterName.eventView,
    AdminAnalyticsCounterName.join,
    AdminAnalyticsCounterName.confirm,
    AdminAnalyticsCounterName.attend,
  ];

  static const _otherNames = [
    AdminAnalyticsCounterName.screenView,
    AdminAnalyticsCounterName.create,
    AdminAnalyticsCounterName.publish,
    AdminAnalyticsCounterName.report,
    AdminAnalyticsCounterName.shareOpened,
  ];

  static const _platforms = [
    AdminAnalyticsCounterPlatform.ios,
    AdminAnalyticsCounterPlatform.android,
    AdminAnalyticsCounterPlatform.web,
  ];

  /// The counters of the seed, newest day first.
  List<AdminAnalyticsCounter> _counters() {
    final today = FakeAnalyticsServer.almatyDate(_now());
    const categories = FakeAnalyticsCategoryRemoteDataSource.seededCategories;
    final rows = <AdminAnalyticsCounter>[];
    for (var d = 0; d < seededDays; d++) {
      final date = DateTime.utc(today.year, today.month, today.day - d);
      final day = _date(date);
      final dayFactor = 5 + (date.day * 7 + date.month) % 9;
      for (var p = 0; p < _platforms.length; p++) {
        final platform = _platforms[p];
        final platformFactor = [10, 12, 6][p];
        for (final name in _funnelNames) {
          final base = switch (name) {
            AdminAnalyticsCounterName.eventView => 100,
            AdminAnalyticsCounterName.join => 40,
            AdminAnalyticsCounterName.confirm => 30,
            _ => 22,
          };
          for (var c = 0; c < categories.length; c++) {
            rows.add(
              AdminAnalyticsCounter(
                day: day,
                name: name,
                platform: platform,
                appVersion: platform == AdminAnalyticsCounterPlatform.web
                    ? null
                    : '1.${d ~/ 40}.0',
                screen: name == AdminAnalyticsCounterName.eventView
                    ? 'event_page'
                    : null,
                categoryId: categories[c].id,
                eventType: (c + d).isEven
                    ? AdminAnalyticsCounterEventType.public
                    : AdminAnalyticsCounterEventType.private,
                count: base * platformFactor * dayFactor ~/ 100 + c,
              ),
            );
          }
        }
        for (final name in _otherNames) {
          rows.add(
            AdminAnalyticsCounter(
              day: day,
              name: name,
              platform: platform,
              appVersion: platform == AdminAnalyticsCounterPlatform.web
                  ? null
                  : '1.${d ~/ 40}.0',
              screen: name == AdminAnalyticsCounterName.screenView
                  ? 'feed'
                  : null,
              categoryId: null,
              eventType: null,
              count: 30 * platformFactor * dayFactor ~/ 100,
            ),
          );
        }
      }
    }
    return rows;
  }

  bool _matches(
    AdminAnalyticsCounter row,
    DateTime from,
    DateTime to, {
    ClientPlatform? platform,
    String? categoryId,
    EventType? eventType,
    AdminAnalyticsCounterName? name,
  }) {
    final day = FakeAnalyticsServer.parseDate(row.day);
    if (day == null || day.isBefore(from) || day.isAfter(to)) return false;
    if (name != null && row.name != name) return false;
    if (platform != null && row.platform?.value != platform.value) return false;
    if (categoryId != null && row.categoryId != categoryId) return false;
    if (eventType != null && row.eventType?.value != eventType.value) {
      return false;
    }
    return true;
  }

  @override
  Future<AdminAnalyticsFunnelResponse> getFunnel({
    required String from,
    required String to,
    ClientPlatform? platform,
    String? categoryId,
    EventType? eventType,
  }) async {
    await _wait(funnelOp);
    FakeAnalyticsServer.requireRole(
      _session,
      _funnelPath,
      FakeAnalyticsServer.readers,
    );
    final range = FakeAnalyticsServer.range(_funnelPath, from, to);
    final sums = <String, List<int>>{};
    for (final row in _counters()) {
      if (!_funnelNames.contains(row.name) ||
          !_matches(
            row,
            range.from,
            range.to,
            platform: platform,
            categoryId: categoryId,
            eventType: eventType,
          )) {
        continue;
      }
      final steps = sums.putIfAbsent(row.day, () => [0, 0, 0, 0]);
      steps[_funnelNames.indexOf(row.name)] += row.count;
    }
    final days = sums.keys.toList()..sort();
    final totals = [0, 0, 0, 0];
    for (final day in days) {
      for (var i = 0; i < 4; i++) {
        totals[i] += sums[day]?[i] ?? 0;
      }
    }
    AdminAnalyticsFunnelSteps steps(List<int> values) =>
        AdminAnalyticsFunnelSteps(
          view: values[0],
          join: values[1],
          confirm: values[2],
          attend: values[3],
        );
    return AdminAnalyticsFunnelResponse(
      from: from,
      to: to,
      totals: steps(totals),
      days: [
        for (final day in days)
          AdminAnalyticsFunnelDay(day: day, steps: steps(sums[day] ?? totals)),
      ],
    );
  }

  @override
  Future<AdminAnalyticsCounterPageResponse> listCounters({
    required String from,
    required String to,
    required int pageNumber,
    required int limit,
    required String sortKey,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
    AdminAnalyticsCounterName? name,
    ClientPlatform? platform,
  }) async {
    await _wait(countersOp);
    FakeAnalyticsServer.requireRole(
      _session,
      _countersPath,
      FakeAnalyticsServer.readers,
    );
    if (sortKey != 'day' && sortKey != 'count') {
      throw fakeAdminApiError(
        path: _countersPath,
        statusCode: 422,
        errorCode: 'INVALID_SORT_KEY',
      );
    }
    final range = FakeAnalyticsServer.range(_countersPath, from, to);
    final direction =
        sortingMethod == AdminUsersListAccountDeletionsSortingMethod.asc
        ? 1
        : -1;
    final rows =
        [
          for (final row in _counters())
            if (_matches(
              row,
              range.from,
              range.to,
              name: name,
              platform: platform,
            ))
              row,
        ]..sort((a, b) {
          final primary = sortKey == 'count'
              ? a.count.compareTo(b.count)
              : a.day.compareTo(b.day);
          if (primary != 0) return primary * direction;
          final byName = a.name.value.compareTo(b.name.value);
          if (byName != 0) return byName;
          return (a.platform?.value ?? '').compareTo(b.platform?.value ?? '');
        });
    final pages = rows.isEmpty ? 1 : (rows.length / limit).ceil();
    final page = pageNumber.clamp(1, pages);
    return AdminAnalyticsCounterPageResponse(
      items: rows.skip((page - 1) * limit).take(limit).toList(),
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

  Future<void> _wait(String operation) async {
    await FakeCallControl.instance.enter(operation);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  static String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
