import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart';
import 'package:admin_analytics/src/features/funnel/domain/entities/funnel.dart';
import 'package:admin_analytics/src/features/funnel/domain/repositories/funnel_repository.dart';
import 'package:admin_analytics/src/features/funnel/domain/usecases/get_funnel_use_case.dart';
import 'package:admin_analytics/src/features/funnel/domain/usecases/list_counters_use_case.dart';
import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/analytics_fixtures.dart';

class _MockRepository extends Mock implements FunnelRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : 'other',
  (_) => null,
);

void main() {
  late _MockRepository repository;
  late _MockSession session;
  late AnalyticsAccessGuard guard;
  final period = AnalyticsPeriod.lastDays(DateTime(2026, 11, 27), 14);

  setUpAll(() {
    registerFallbackValue(period);
    registerFallbackValue(const FunnelFilters());
    registerFallbackValue(const CounterFilters());
    registerFallbackValue(CounterSortKey.day);
  });

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    guard = AnalyticsAccessGuard(session);
    when(
      () => session.currentStaff,
    ).thenReturn(staffOf(AdminStaffRole.moderator));
    when(
      () => repository.getFunnel(
        period: any(named: 'period'),
        filters: any(named: 'filters'),
      ),
    ).thenAnswer(
      (_) async => Right((
        totals: steps(100, 40, 30, 20),
        days: [FunnelDay(day: '2026-11-26', steps: steps(100, 40, 30, 20))],
      )),
    );
    when(
      () => repository.listCounters(
        period: any(named: 'period'),
        filters: any(named: 'filters'),
        sortKey: any(named: 'sortKey'),
        ascending: any(named: 'ascending'),
        page: any(named: 'page'),
      ),
    ).thenAnswer(
      (_) async => Right(
        CounterPage(
          items: [counter()],
          page: 1,
          totalPages: 1,
          totalItems: 1,
        ),
      ),
    );
  });

  group('GetFunnelUseCase', () {
    test('a moderator reads the funnel, without the user counts', () async {
      final result = await GetFunnelUseCase(repository, guard)(
        GetFunnelParams(
          period: period,
          filters: const FunnelFilters(categoryId: 'cat-sport'),
        ),
      );

      final funnel = result.getOrElse(() => throw StateError('failed'));
      expect(funnel.totals.attend, 20);
      expect(funnel.access.canViewUserCounts, isFalse);
      verify(
        () => repository.getFunnel(
          period: period,
          filters: const FunnelFilters(categoryId: 'cat-sport'),
        ),
      ).called(1);
    });

    test('Support is forbidden without a request', () async {
      when(
        () => session.currentStaff,
      ).thenReturn(staffOf(AdminStaffRole.support));

      final result = await GetFunnelUseCase(repository, guard)(
        GetFunnelParams(period: period),
      );

      expect(_code(result), 'FORBIDDEN');
      verifyNever(
        () => repository.getFunnel(
          period: any(named: 'period'),
          filters: any(named: 'filters'),
        ),
      );
    });

    test('a backwards period is refused with no request', () async {
      final result = await GetFunnelUseCase(repository, guard)(
        GetFunnelParams(
          period: AnalyticsPeriod(
            from: DateTime(2026, 11, 20),
            to: DateTime(2026, 10, 15),
          ),
        ),
      );

      expect(_code(result), 'ANALYTICS_RANGE_INVALID');
    });
  });

  group('ListCountersUseCase', () {
    test('passes the sort and the page', () async {
      await ListCountersUseCase(repository, guard)(
        ListCountersParams(
          period: period,
          sortKey: CounterSortKey.count,
          ascending: true,
          page: 2,
        ),
      );

      verify(
        () => repository.listCounters(
          period: period,
          filters: const CounterFilters(),
          sortKey: CounterSortKey.count,
          ascending: true,
          page: 2,
        ),
      ).called(1);
    });

    test('Support is forbidden without a request', () async {
      when(
        () => session.currentStaff,
      ).thenReturn(staffOf(AdminStaffRole.support));

      final result = await ListCountersUseCase(repository, guard)(
        ListCountersParams(period: period),
      );

      expect(_code(result), 'FORBIDDEN');
    });
  });
}
