import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/domain/usecases/list_analytics_categories_use_case.dart';
import 'package:admin_analytics/src/common/presentation/blocs/categories/analytics_categories_bloc.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_analytics/src/features/metrics/domain/usecases/get_metrics_use_case.dart';
import 'package:admin_analytics/src/features/metrics/domain/usecases/list_event_metrics_use_case.dart';
import 'package:admin_analytics/src/features/metrics/presentation/blocs/metrics/metrics_bloc.dart';
import 'package:admin_analytics/src/features/metrics/presentation/widgets/metrics_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/analytics_fixtures.dart';

class _MockGet extends Mock implements GetMetricsUseCase {}

class _MockList extends Mock implements ListEventMetricsUseCase {}

class _MockCategories extends Mock implements ListAnalyticsCategoriesUseCase {}

final _period = AnalyticsPeriod.lastDays(DateTime(2026, 11, 27), 28);

void main() {
  late _MockGet get;
  late _MockList list;
  late _MockCategories categories;

  setUpAll(() {
    registerFallbackValue(
      GetMetricsParams(period: _period),
    );
    registerFallbackValue(
      ListEventMetricsParams(period: _period, page: 1),
    );
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    get = _MockGet();
    list = _MockList();
    categories = _MockCategories();
    when(() => get(any())).thenAnswer((_) async => Right(metricsOverview()));
    when(() => categories(any())).thenAnswer(
      (_) async => const Right([sportCategory, gamesCategory]),
    );
  });

  Future<void> pump(WidgetTester tester) async {
    useDesktopWindow(tester);
    final metrics = MetricsBloc(get, list, now: () => fixtureNow)
      ..add(const MetricsStartedEvent());
    addTearDown(metrics.close);
    final cats = AnalyticsCategoriesBloc(categories)
      ..add(const AnalyticsCategoriesStartedEvent());
    addTearDown(cats.close);
    await tester.pumpWidget(
      analyticsApp(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: metrics),
            BlocProvider.value(value: cats),
          ],
          child: const MetricsView(),
        ),
      ),
    );
    await settle(tester);
  }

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

    expect(labels, containsAll(['Event ID', 'Type', 'Category', 'Start date']));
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
    expect(find.text('Event ID'), findsNWidgets(2));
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
}
