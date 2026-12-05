import 'package:admin_analytics/src/common/domain/entities/analytics_csv.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart';
import 'package:admin_analytics/src/common/domain/services/csv_file_saver.dart';
import 'package:admin_analytics/src/features/user_counts/domain/entities/kz_user_count_summary.dart';
import 'package:admin_analytics/src/features/user_counts/domain/repositories/user_counts_repository.dart';
import 'package:admin_analytics/src/features/user_counts/domain/usecases/export_kz_user_counts_use_case.dart';
import 'package:admin_analytics/src/features/user_counts/domain/usecases/get_kz_user_count_summary_use_case.dart';
import 'package:admin_analytics/src/features/user_counts/domain/usecases/list_kz_user_counts_use_case.dart';
import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/analytics_fixtures.dart';

class _MockRepository extends Mock implements UserCountsRepository {}

class _MockSaver extends Mock implements CsvFileSaver {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : 'other',
  (_) => null,
);

void main() {
  late _MockRepository repository;
  late _MockSaver saver;
  late _MockSession session;
  late AnalyticsAccessGuard guard;
  final period = AnalyticsPeriod.lastDays(DateTime(2026, 11, 27), 31);

  setUpAll(() {
    registerFallbackValue(period);
    registerFallbackValue(const AnalyticsCsv(fileName: 'f', content: 'c'));
  });

  setUp(() {
    repository = _MockRepository();
    saver = _MockSaver();
    session = _MockSession();
    guard = AnalyticsAccessGuard(session);
    when(
      () => session.currentStaff,
    ).thenReturn(staffOf(AdminStaffRole.admin));
    when(
      () => repository.getSummary(),
    ).thenAnswer((_) async => Right(kzSummary()));
    when(
      () => repository.listDailyCounts(
        period: any(named: 'period'),
        page: any(named: 'page'),
      ),
    ).thenAnswer(
      (_) async => const Right(
        KzDailyCountPage(
          items: [KzDailyCount(day: '2026-11-26', count: 63250)],
          page: 1,
          totalPages: 1,
          totalItems: 1,
        ),
      ),
    );
    when(
      () => repository.exportCsv(any()),
    ).thenAnswer((_) async => const Right('date,count\n2026-11-26,63250'));
    when(() => saver.save(any())).thenAnswer((_) async => const Right(unit));
  });

  group('GetKzUserCountSummaryUseCase', () {
    test('an admin reads the summary', () async {
      final result = await GetKzUserCountSummaryUseCase(repository, guard)(
        const NoParams(),
      );

      expect(
        result
            .getOrElse(() => throw StateError('failed'))
            .summary
            .averageDailyLastMonth,
        62400,
      );
    });

    test('a moderator is forbidden without a request', () async {
      when(
        () => session.currentStaff,
      ).thenReturn(staffOf(AdminStaffRole.moderator));

      final result = await GetKzUserCountSummaryUseCase(repository, guard)(
        const NoParams(),
      );

      expect(_code(result), 'FORBIDDEN');
      verifyNever(() => repository.getSummary());
    });
  });

  group('ListKzUserCountsUseCase', () {
    test('lists the page of the period', () async {
      await ListKzUserCountsUseCase(repository, guard)(
        ListKzUserCountsParams(period: period, page: 2),
      );

      verify(
        () => repository.listDailyCounts(period: period, page: 2),
      ).called(1);
    });

    test('a moderator is forbidden without a request', () async {
      when(
        () => session.currentStaff,
      ).thenReturn(staffOf(AdminStaffRole.moderator));

      final result = await ListKzUserCountsUseCase(repository, guard)(
        ListKzUserCountsParams(period: period),
      );

      expect(_code(result), 'FORBIDDEN');
    });
  });

  group('ExportKzUserCountsUseCase', () {
    test('exports the period and saves dates and counts only', () async {
      final result = await ExportKzUserCountsUseCase(
        repository,
        saver,
        guard,
      )(period);

      expect(result.isRight(), isTrue);
      final saved =
          verify(() => saver.save(captureAny())).captured.single
              as AnalyticsCsv;
      expect(
        saved.fileName,
        'kezin-users-kazakhstan-2026-10-28_2026-11-27.csv',
      );
      expect(saved.content.split('\n').first, 'date,count');
    });

    test('a moderator is forbidden without a request', () async {
      when(
        () => session.currentStaff,
      ).thenReturn(staffOf(AdminStaffRole.moderator));

      final result = await ExportKzUserCountsUseCase(
        repository,
        saver,
        guard,
      )(period);

      expect(_code(result), 'FORBIDDEN');
      verifyNever(() => repository.exportCsv(any()));
      verifyNever(() => saver.save(any()));
    });

    test('a failure saves nothing', () async {
      when(() => repository.exportCsv(any())).thenAnswer(
        (_) async => Left(apiFailure(422, 'ANALYTICS_RANGE_INVALID')),
      );

      final result = await ExportKzUserCountsUseCase(
        repository,
        saver,
        guard,
      )(period);

      expect(_code(result), 'ANALYTICS_RANGE_INVALID');
      verifyNever(() => saver.save(any()));
    });
  });
}
