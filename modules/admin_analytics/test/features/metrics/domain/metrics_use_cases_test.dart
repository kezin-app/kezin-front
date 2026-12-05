import 'package:admin_analytics/src/common/domain/entities/analytics_csv.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart';
import 'package:admin_analytics/src/common/domain/services/csv_file_saver.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_analytics/src/features/metrics/domain/repositories/metrics_repository.dart';
import 'package:admin_analytics/src/features/metrics/domain/usecases/export_metrics_use_case.dart';
import 'package:admin_analytics/src/features/metrics/domain/usecases/get_metrics_use_case.dart';
import 'package:admin_analytics/src/features/metrics/domain/usecases/list_event_metrics_use_case.dart';
import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/analytics_fixtures.dart';

class _MockRepository extends Mock implements MetricsRepository {}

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
  final period = AnalyticsPeriod.lastDays(DateTime(2026, 11, 27), 28);
  final overview = metricsOverview();

  setUpAll(() {
    registerFallbackValue(period);
    registerFallbackValue(const MetricsFilters());
    registerFallbackValue(
      const AnalyticsCsv(fileName: 'f.csv', content: 'c'),
    );
    registerFallbackValue(
      const MetricsExportRequest(
        block: MetricsExportBlock.weekly,
        from: '2026-11-01',
        to: '2026-11-27',
      ),
    );
  });

  setUp(() {
    repository = _MockRepository();
    saver = _MockSaver();
    session = _MockSession();
    guard = AnalyticsAccessGuard(session);
    when(
      () => session.currentStaff,
    ).thenReturn(staffOf(AdminStaffRole.admin));
    when(() => repository.listWeekly(any())).thenAnswer(
      (_) async => Right(overview.weekly),
    );
    when(
      () => repository.listEvents(
        period: any(named: 'period'),
        filters: any(named: 'filters'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((_) async => Right(overview.events));
    when(() => repository.exportCsv(any())).thenAnswer(
      (_) async => const Right('week_start,weekly_attended_participations'),
    );
    when(() => saver.save(any())).thenAnswer((_) async => const Right(unit));
  });

  group('GetMetricsUseCase', () {
    test('reads the weeks and the first page of events', () async {
      final result = await GetMetricsUseCase(repository, guard)(
        GetMetricsParams(period: period),
      );

      final value = result.getOrElse(() => throw StateError('failed'));
      expect(value.weekly.items.single.attended, 15);
      expect(value.events.items, hasLength(1));
      expect(value.access.canExport, isTrue);
      verify(() => repository.listWeekly(period)).called(1);
    });

    test('a moderator gets the figures without the export', () async {
      when(
        () => session.currentStaff,
      ).thenReturn(staffOf(AdminStaffRole.moderator));

      final result = await GetMetricsUseCase(repository, guard)(
        GetMetricsParams(period: period),
      );

      expect(
        result.getOrElse(() => throw StateError('failed')).access.canExport,
        isFalse,
      );
    });

    test('Support is forbidden without a request', () async {
      when(
        () => session.currentStaff,
      ).thenReturn(staffOf(AdminStaffRole.support));

      final result = await GetMetricsUseCase(repository, guard)(
        GetMetricsParams(period: period),
      );

      expect(_code(result), 'FORBIDDEN');
      verifyNever(() => repository.listWeekly(any()));
    });

    test(
      'a period that starts after it ends is refused with no request',
      () async {
        final result = await GetMetricsUseCase(repository, guard)(
          GetMetricsParams(
            period: AnalyticsPeriod(
              from: DateTime(2026, 11, 20),
              to: DateTime(2026, 10, 15),
            ),
          ),
        );

        expect(_code(result), 'ANALYTICS_RANGE_INVALID');
        verifyNever(() => repository.listWeekly(any()));
      },
    );

    test('a failure of the weeks stops the load', () async {
      when(() => repository.listWeekly(any())).thenAnswer(
        (_) async => Left(apiFailure(422, 'ANALYTICS_RANGE_INVALID')),
      );

      final result = await GetMetricsUseCase(repository, guard)(
        GetMetricsParams(period: period),
      );

      expect(_code(result), 'ANALYTICS_RANGE_INVALID');
      verifyNever(
        () => repository.listEvents(
          period: any(named: 'period'),
          filters: any(named: 'filters'),
          page: any(named: 'page'),
        ),
      );
    });
  });

  group('ListEventMetricsUseCase', () {
    test('asks for the page of the filters', () async {
      const filters = MetricsFilters(categoryId: 'cat-sport');

      await ListEventMetricsUseCase(repository, guard)(
        ListEventMetricsParams(period: period, page: 3, filters: filters),
      );

      verify(
        () => repository.listEvents(
          period: period,
          filters: filters,
          page: 3,
        ),
      ).called(1);
    });
  });

  group('ExportMetricsUseCase', () {
    const request = MetricsExportRequest(
      block: MetricsExportBlock.events,
      from: '2026-11-01',
      to: '2026-11-27',
      filters: MetricsFilters(categoryId: 'cat-sport'),
    );

    test('exports with the filters on screen and saves the file', () async {
      final result = await ExportMetricsUseCase(repository, saver, guard)(
        request,
      );

      expect(result.isRight(), isTrue);
      verify(() => repository.exportCsv(request)).called(1);
      final saved =
          verify(() => saver.save(captureAny())).captured.single
              as AnalyticsCsv;
      expect(saved.fileName, 'kezin-metrics-events-2026-11-01_2026-11-27.csv');
      expect(saved.content, startsWith('week_start'));
    });

    test('a moderator is forbidden without a request', () async {
      when(
        () => session.currentStaff,
      ).thenReturn(staffOf(AdminStaffRole.moderator));

      final result = await ExportMetricsUseCase(repository, saver, guard)(
        request,
      );

      expect(_code(result), 'FORBIDDEN');
      verifyNever(() => repository.exportCsv(any()));
      verifyNever(() => saver.save(any()));
    });

    test('a failure saves nothing', () async {
      when(() => repository.exportCsv(any())).thenAnswer(
        (_) async => Left(apiFailure(422, 'ANALYTICS_RANGE_INVALID')),
      );

      final result = await ExportMetricsUseCase(repository, saver, guard)(
        request,
      );

      expect(_code(result), 'ANALYTICS_RANGE_INVALID');
      verifyNever(() => saver.save(any()));
    });

    test('a browser that cannot save is a failure', () async {
      when(
        () => saver.save(any()),
      ).thenAnswer((_) async => const Left(UnknownFailure(source: 'saver')));

      final result = await ExportMetricsUseCase(repository, saver, guard)(
        request,
      );

      expect(result.isLeft(), isTrue);
    });
  });
}
