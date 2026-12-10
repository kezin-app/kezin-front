import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_analytics/features/user_counts/data/datasources/fake_user_counts_remote_data_source.dart';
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
  FakeUserCountsRemoteDataSource sourceOf(
    AdminStaffRole role, {
    int baseCount = 58000,
  }) => FakeUserCountsRemoteDataSource.withClock(
    () => fixtureNow,
    _Session(role),
    baseCount: baseCount,
  );

  group('FakeUserCountsRemoteDataSource', () {
    test('the summary is the mean of the last calendar month', () async {
      final source = sourceOf(AdminStaffRole.admin);
      final summary = await source.getSummary();
      final october = await source.listDailyCounts(
        from: '2026-10-01',
        to: '2026-10-31',
        pageNumber: 1,
        limit: 100,
        sortingMethod: AdminUsersListAccountDeletionsSortingMethod.asc,
      );

      expect(summary.lastMonth, '2026-10');
      expect(october.items, hasLength(31));
      final mean = october.items.fold<int>(0, (sum, d) => sum + d.count) / 31;
      expect(summary.averageDailyLastMonth, mean.round());
      expect(summary.monthsIncluded, 6);
      expect(summary.latestDay, '2026-11-26');
      expect(summary.thresholdExceeded, isFalse);
      expect(summary.alertThreshold.value, 80000);
      expect(summary.guestEstimate?.isEstimate.value, isTrue);
      expect(summary.methodVersion, 'kz-v1');
    });

    test('the early warning follows an average above 80 000', () async {
      final summary = await sourceOf(
        AdminStaffRole.superAdmin,
        baseCount: 80000,
      ).getSummary();

      expect(summary.averageDailyLastMonth, greaterThan(80000));
      expect(summary.thresholdExceeded, isTrue);
    });

    test('lists one count per day, newest first, with the job time', () async {
      final response = await sourceOf(AdminStaffRole.admin).listDailyCounts(
        from: '2026-11-01',
        to: '2026-11-30',
        pageNumber: 1,
        limit: 31,
        sortingMethod: AdminUsersListAccountDeletionsSortingMethod.desc,
      );

      // Today is the 27th: the job of the 26th ran at 00:15 of the 27th.
      expect(response.items.first.day, '2026-11-26');
      expect(response.items.last.day, '2026-11-01');
      expect(response.items, hasLength(26));
      expect(response.items.first.toJson().keys.toSet(), {
        'day',
        'count',
        'method_version',
        'computed_at',
      });
    });

    test('the CSV has dates and counts only', () async {
      final csv = await sourceOf(
        AdminStaffRole.admin,
      ).exportCsv(from: '2026-11-01', to: '2026-11-03');

      final lines = csv.split('\n');
      expect(lines.first, 'date,count');
      expect(lines, hasLength(4));
      expect(lines[1], startsWith('2026-11-01,'));
      for (final line in lines.skip(1)) {
        expect(RegExp(r'^\d{4}-\d{2}-\d{2},\d+$').hasMatch(line), isTrue);
      }
    });

    test(
      'a moderator and Support are forbidden; a long range is refused',
      () async {
        Future<Object?> failure(Future<Object?> call) async {
          try {
            await call;
          } on Object catch (error) {
            return error;
          }
          return null;
        }

        final moderator = await failure(
          sourceOf(AdminStaffRole.moderator).getSummary(),
        );
        final support = await failure(
          sourceOf(AdminStaffRole.support).exportCsv(
            from: '2026-11-01',
            to: '2026-11-03',
          ),
        );
        final range = await failure(
          sourceOf(AdminStaffRole.admin).exportCsv(
            from: '2025-01-01',
            to: '2026-11-03',
          ),
        );

        expect(_errorCode(moderator), 'FORBIDDEN');
        expect(_errorCode(support), 'FORBIDDEN');
        expect(_errorCode(range), 'ANALYTICS_RANGE_INVALID');
      },
    );
  });
}
