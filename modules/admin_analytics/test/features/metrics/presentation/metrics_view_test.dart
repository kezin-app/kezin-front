import 'package:admin_analytics/src/common/domain/entities/analytics_access.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_csv.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/domain/usecases/list_analytics_categories_use_case.dart';
import 'package:admin_analytics/src/common/presentation/blocs/categories/analytics_categories_bloc.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_analytics/src/features/metrics/domain/usecases/export_metrics_use_case.dart';
import 'package:admin_analytics/src/features/metrics/domain/usecases/get_metrics_use_case.dart';
import 'package:admin_analytics/src/features/metrics/domain/usecases/list_event_metrics_use_case.dart';
import 'package:admin_analytics/src/features/metrics/presentation/blocs/metrics/metrics_bloc.dart';
import 'package:admin_analytics/src/features/metrics/presentation/blocs/metrics_export/metrics_export_bloc.dart';
import 'package:admin_analytics/src/features/metrics/presentation/widgets/metrics_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/analytics_fixtures.dart';

class _MockGet extends Mock implements GetMetricsUseCase {}

class _MockList extends Mock implements ListEventMetricsUseCase {}

class _MockExport extends Mock implements ExportMetricsUseCase {}

class _MockCategories extends Mock implements ListAnalyticsCategoriesUseCase {}

final _period = AnalyticsPeriod.lastDays(DateTime(2026, 11, 27), 28);

void main() {
  late _MockGet get;
  late _MockList list;
  late _MockExport export;
  late _MockCategories categories;

  setUpAll(() {
    registerFallbackValue(
      GetMetricsParams(period: _period),
    );
    registerFallbackValue(
      ListEventMetricsParams(period: _period, page: 1),
    );
    registerFallbackValue(
      const MetricsExportRequest(
        block: MetricsExportBlock.weekly,
        from: 'a',
        to: 'b',
      ),
    );
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    get = _MockGet();
    list = _MockList();
    export = _MockExport();
    categories = _MockCategories();
    when(() => get(any())).thenAnswer((_) async => Right(metricsOverview()));
    when(() => categories(any())).thenAnswer(
      (_) async => const Right([sportCategory, gamesCategory]),
    );
  });

  Future<void> pump(WidgetTester tester) async {
    useDesktopWindow(tester);
    final metrics = MetricsBloc(
      get,
      list,
      accessUseCase(),
      now: () => fixtureNow,
    )..add(const MetricsStartedEvent());
    addTearDown(metrics.close);
    final exports = MetricsExportBloc(export);
    addTearDown(exports.close);
    final cats = AnalyticsCategoriesBloc(categories)
      ..add(const AnalyticsCategoriesStartedEvent());
    addTearDown(cats.close);
    await tester.pumpWidget(
      analyticsApp(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: metrics),
            BlocProvider.value(value: exports),
            BlocProvider.value(value: cats),
          ],
          child: const MetricsView(),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> tapExport(WidgetTester tester, String semantics) async {
    final button = find.bySemanticsLabel(semantics);
    await tester.ensureVisible(button.first);
    await tester.tap(button.first);
    await settle(tester);
  }

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('shows the three blocks and when it was recalculated', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Metrics'), findsWidgets);
    expect(find.text('Weekly Attended Participations'), findsOneWidget);
    expect(find.text('Attendance Rate per event'), findsOneWidget);
    expect(find.text('Fill Rate per event'), findsOneWidget);
    expect(find.textContaining('Recalculated'), findsOneWidget);
    expect(find.text('Nov 16, 2026'), findsOneWidget);
    // The weekly figure is the server's: 3 events of 8, 5 and 0 records give
    // the 15 the server sent; the screen adds nothing up.
    expect(find.text('15'), findsOneWidget);
  });

  testWidgets('shows a rate as sent, "n/a" with no confirmations and no rate '
      'for a not recorded event', (tester) async {
    when(() => get(any())).thenAnswer(
      (_) async => Right(
        metricsOverview(
          events: [
            eventMetric(),
            eventMetric(
              id: 'event-zero',
              confirmations: 0,
              records: 0,
              attendanceRate: null,
              atStart: 4,
              capacity: 5,
            ),
            eventMetric(
              id: 'event-missed',
              status: MetricsRecordingStatus.notRecorded,
              records: 0,
              confirmations: null,
              attendanceRate: null,
              atStart: null,
              fillRate: null,
            ),
          ],
        ),
      ),
    );

    await pump(tester);

    expect(find.text('70 %'), findsOneWidget);
    expect(find.text('n/a'), findsOneWidget);
    expect(find.text('80 %'), findsNWidgets(2));
    expect(find.text('Not recorded'), findsNWidgets(2));
    // The not recorded event has a row and a status but no rate.
    expect(find.text('event-missed'), findsNWidgets(2));
    expect(find.text('0 %'), findsNothing);
  });

  testWidgets('shows an empty state for a period with no events', (
    tester,
  ) async {
    when(() => get(any())).thenAnswer(
      (_) async => Right(metricsOverview(weeks: [], events: [])),
    );

    await pump(tester);

    expect(find.text('No weeks in this period'), findsOneWidget);
    expect(find.text('No events in this period'), findsNWidgets(2));
  });

  testWidgets('has no column that identifies a person (R14, AC19)', (
    tester,
  ) async {
    await pump(tester);

    final labels = [
      for (final table in tester.widgetList<KezinTable<EventMetric>>(
        find.byType(KezinTable<EventMetric>),
      ))
        for (final column in table.columns) column.label,
      for (final table in tester.widgetList<KezinTable<WeeklyMetric>>(
        find.byType(KezinTable<WeeklyMetric>),
      ))
        for (final column in table.columns) column.label,
    ];

    expect(labels, containsAll(['Event ID, type, category', 'Start date']));
    expect(labels, contains('Recording status'));
    expect(
      labels.where(
        (label) => RegExp(
          'name|phone|user|profile|link|e-?mail',
          caseSensitive: false,
        ).hasMatch(label),
      ),
      isEmpty,
    );
    expect(find.text('Event ID, type, category'), findsNWidgets(2));
  });

  testWidgets('reloads the tables with the filters chosen', (tester) async {
    await pump(tester);
    clearInteractions(get);

    await tester.tap(find.byType(KezinSelectField<AnalyticsEventType>));
    await settle(tester);
    await tester.tap(find.text('Private').last);
    await settle(tester);

    final params =
        verify(() => get(captureAny())).captured.single as GetMetricsParams;
    expect(params.filters.eventType, AnalyticsEventType.private);
    expect(params.filters.categoryId, isNull);
  });

  testWidgets('shows the message of ANALYTICS_RANGE_INVALID', (tester) async {
    when(() => get(any())).thenAnswer(
      (_) async => Left(apiFailure(422, 'ANALYTICS_RANGE_INVALID')),
    );

    await pump(tester);

    expect(find.textContaining('The period is not valid'), findsOneWidget);
    expect(find.text('Weekly Attended Participations'), findsNothing);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('a 403 shows "Not available for your role"', (tester) async {
    when(
      () => get(any()),
    ).thenAnswer((_) async => Left(apiFailure(403, 'FORBIDDEN')));

    await pump(tester);

    expect(find.text('Not available for your role'), findsOneWidget);
    expect(find.text('Weekly Attended Participations'), findsNothing);
  });

  group('export', () {
    testWidgets('an admin exports a block with the period and the filters '
        'on screen', (tester) async {
      when(() => export(any())).thenAnswer(
        (_) async => const Right(AnalyticsCsv(fileName: 'f.csv', content: 'c')),
      );
      await pump(tester);

      await tapExport(tester, 'Export Weekly Attended Participations as CSV');
      await tapExport(tester, 'Export the figures of each event as CSV');

      final requests = verify(
        () => export(captureAny()),
      ).captured.cast<MetricsExportRequest>();
      expect(requests.map((r) => r.block), [
        MetricsExportBlock.weekly,
        MetricsExportBlock.events,
      ]);
      expect(requests.first.from, '2026-10-31');
      expect(requests.first.to, '2026-11-27');
      expect(find.text('The CSV file is downloading.'), findsOneWidget);
    });

    testWidgets('a failed export says so', (tester) async {
      when(() => export(any())).thenAnswer(
        (_) async => Left(apiFailure(422, 'ANALYTICS_RANGE_INVALID')),
      );
      await pump(tester);

      await tapExport(tester, 'Export Weekly Attended Participations as CSV');

      expect(find.textContaining('The period is not valid'), findsOneWidget);
    });

    testWidgets('a moderator sees no export action', (tester) async {
      when(() => get(any())).thenAnswer(
        (_) async => Right(
          metricsOverview(access: const AnalyticsAccess.readOnly()),
        ),
      );

      await pump(tester);

      expect(find.text('Export CSV'), findsNothing);
      expect(find.text('Weekly Attended Participations'), findsOneWidget);
    });
  });
}
