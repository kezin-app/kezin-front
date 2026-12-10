import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_analytics/features/funnel/data/datasources/fake_funnel_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/analytics_fixtures.dart';

class _Session implements AdminStaffSessionContract {
  _Session(this.role);

  final AdminStaffRole role;

  @override
  AdminCurrentStaff? get currentStaff => staffOf(role);

  @override
  Stream<AdminCurrentStaff?> get currentStaffChanges => const Stream.empty();
}

String? _errorCode(Object? error) {
  final body = error is DioException ? error.response?.data : null;
  if (body is! Map<String, Object?>) return null;
  final details = body['details'];
  return details is Map<String, Object?>
      ? details['error_code'] as String?
      : null;
}

void main() {
  FakeFunnelRemoteDataSource sourceOf(AdminStaffRole role) =>
      FakeFunnelRemoteDataSource.withClock(() => fixtureNow, _Session(role));

  const from = '2026-11-01';
  const to = '2026-11-14';

  group('FakeFunnelRemoteDataSource', () {
    test('adds the four counters per day and in total', () async {
      final response = await sourceOf(
        AdminStaffRole.moderator,
      ).getFunnel(from: from, to: to);

      expect(response.days, hasLength(14));
      expect(response.days.first.day, from);
      final sumOfViews = response.days.fold<int>(
        0,
        (sum, d) => sum + d.steps.view,
      );
      expect(response.totals.view, sumOfViews);
      expect(response.totals.view, greaterThan(response.totals.join));
      expect(response.totals.join, greaterThan(response.totals.confirm));
      expect(response.totals.confirm, greaterThan(response.totals.attend));
    });

    test('narrows by platform, category and event type', () async {
      final source = sourceOf(AdminStaffRole.admin);
      final all = await source.getFunnel(from: from, to: to);
      final ios = await source.getFunnel(
        from: from,
        to: to,
        platform: ClientPlatform.ios,
      );
      final category = await source.getFunnel(
        from: from,
        to: to,
        categoryId: '00000000-0000-4000-8000-000000000101',
      );
      final private = await source.getFunnel(
        from: from,
        to: to,
        eventType: EventType.private,
      );

      expect(ios.totals.view, lessThan(all.totals.view));
      expect(category.totals.view, lessThan(all.totals.view));
      expect(private.totals.view, lessThan(all.totals.view));
    });

    test('lists counters sorted by day or count and pages them', () async {
      final source = sourceOf(AdminStaffRole.admin);

      final byDay = await source.listCounters(
        from: from,
        to: to,
        pageNumber: 1,
        limit: 25,
        sortKey: 'day',
        sortingMethod: AdminUsersListAccountDeletionsSortingMethod.desc,
      );
      final byCount = await source.listCounters(
        from: from,
        to: to,
        pageNumber: 1,
        limit: 25,
        sortKey: 'count',
        sortingMethod: AdminUsersListAccountDeletionsSortingMethod.asc,
      );
      final joins = await source.listCounters(
        from: from,
        to: to,
        pageNumber: 1,
        limit: 25,
        sortKey: 'day',
        sortingMethod: AdminUsersListAccountDeletionsSortingMethod.desc,
        name: AdminAnalyticsCounterName.join,
        platform: ClientPlatform.web,
      );

      expect(byDay.items.first.day, to);
      expect(byDay.pagination.totalPages, greaterThan(1));
      expect(
        byCount.items.map((c) => c.count),
        orderedEquals([...byCount.items.map((c) => c.count)]..sort()),
      );
      expect(joins.items.every((c) => c.name.value == 'join'), isTrue);
      expect(joins.items.every((c) => c.platform?.value == 'web'), isTrue);
    });

    test('a counter row holds no person, device or session', () async {
      final response = await sourceOf(AdminStaffRole.admin).listCounters(
        from: from,
        to: to,
        pageNumber: 1,
        limit: 5,
        sortKey: 'day',
        sortingMethod: AdminUsersListAccountDeletionsSortingMethod.desc,
      );

      expect(response.items.first.toJson().keys.toSet(), {
        'day',
        'name',
        'platform',
        'app_version',
        'screen',
        'category_id',
        'event_type',
        'count',
      });
    });

    test('refuses a bad sort key, a long range and Support', () async {
      Future<Object?> failure(Future<Object?> call) async {
        try {
          await call;
        } on Object catch (error) {
          return error;
        }
        return null;
      }

      final source = sourceOf(AdminStaffRole.admin);
      final sortKey = await failure(
        source.listCounters(
          from: from,
          to: to,
          pageNumber: 1,
          limit: 5,
          sortKey: 'name',
          sortingMethod: AdminUsersListAccountDeletionsSortingMethod.asc,
        ),
      );
      final range = await failure(
        source.getFunnel(from: '2025-01-01', to: to),
      );
      final support = await failure(
        sourceOf(AdminStaffRole.support).getFunnel(from: from, to: to),
      );

      expect(_errorCode(sortKey), 'INVALID_SORT_KEY');
      expect(_errorCode(range), 'ANALYTICS_RANGE_INVALID');
      expect(_errorCode(support), 'FORBIDDEN');
    });
  });
}
