import 'package:admin_analytics/src/common/domain/entities/analytics_access.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/domain/usecases/list_analytics_categories_use_case.dart';
import 'package:admin_analytics/src/common/presentation/blocs/categories/analytics_categories_bloc.dart';
import 'package:admin_analytics/src/features/funnel/domain/entities/funnel.dart';
import 'package:admin_analytics/src/features/funnel/domain/usecases/get_funnel_use_case.dart';
import 'package:admin_analytics/src/features/funnel/domain/usecases/list_counters_use_case.dart';
import 'package:admin_analytics/src/features/funnel/presentation/blocs/counters/counters_bloc.dart';
import 'package:admin_analytics/src/features/funnel/presentation/blocs/funnel/funnel_bloc.dart';
import 'package:admin_analytics/src/features/funnel/presentation/widgets/funnel_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/analytics_fixtures.dart';

class _MockFunnel extends Mock implements GetFunnelUseCase {}

class _MockCounters extends Mock implements ListCountersUseCase {}

class _MockCategories extends Mock implements ListAnalyticsCategoriesUseCase {}

final _period = AnalyticsPeriod.lastDays(DateTime(2026, 11, 27), 28);

Funnel _funnel({List<FunnelDay>? days}) => Funnel(
  totals: steps(1234, 567, 345, 234),
  days:
      days ??
      [
        FunnelDay(day: '2026-11-25', steps: steps(600, 240, 180, 120)),
        FunnelDay(day: '2026-11-26', steps: steps(600, 240, 180, 120)),
      ],
  access: const AnalyticsAccess.readOnly(),
);

CounterPage _counters(List<Counter> items) => CounterPage(
  items: items,
  page: 1,
  totalPages: 1,
  totalItems: items.length,
);

void main() {
  late _MockFunnel getFunnel;
  late _MockCounters listCounters;
  late _MockCategories categories;

  setUpAll(() {
    registerFallbackValue(GetFunnelParams(period: _period));
    registerFallbackValue(ListCountersParams(period: _period));
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    getFunnel = _MockFunnel();
    listCounters = _MockCounters();
    categories = _MockCategories();
    when(() => getFunnel(any())).thenAnswer((_) async => Right(_funnel()));
    when(() => listCounters(any())).thenAnswer(
      (_) async => Right(
        _counters([
          counter(count: 777),
          counter(name: CounterName.attend, count: 12, day: '2026-11-25'),
        ]),
      ),
    );
    when(() => categories(any())).thenAnswer(
      (_) async => const Right([sportCategory, gamesCategory]),
    );
  });

  Future<void> pump(WidgetTester tester) async {
    useDesktopWindow(tester);
    final funnel = FunnelBloc(getFunnel, accessUseCase(), now: () => fixtureNow)
      ..add(const FunnelStartedEvent());
    addTearDown(funnel.close);
    final counters = CountersBloc(listCounters, now: () => fixtureNow)
      ..add(const CountersStartedEvent());
    addTearDown(counters.close);
    final cats = AnalyticsCategoriesBloc(categories)
      ..add(const AnalyticsCategoriesStartedEvent());
    addTearDown(cats.close);
    await tester.pumpWidget(
      analyticsApp(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: funnel),
            BlocProvider.value(value: counters),
            BlocProvider.value(value: cats),
          ],
          child: const FunnelView(),
        ),
      ),
    );
    await settle(tester);
  }

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('shows the sums per day and in total', (tester) async {
    await pump(tester);

    expect(find.text('Funnel'), findsWidgets);
    expect(find.text('Total for the period'), findsOneWidget);
    expect(find.text('1,234'), findsOneWidget);
    expect(find.text('567'), findsOneWidget);
    expect(find.text('345'), findsOneWidget);
    expect(find.text('234'), findsOneWidget);
    expect(find.text('Nov 25, 2026'), findsWidgets);
    expect(find.text('Nov 26, 2026'), findsWidgets);
  });

  testWidgets('says that attend counts participant records only and that '
      'these are counters, not people', (tester) async {
    await pump(tester);

    expect(find.text('Counters, not people'), findsOneWidget);
    expect(
      find.textContaining(
        'Attended counts participant Attendance Records only',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining("the Organizer's automatic record is not counted"),
      findsOneWidget,
    );
  });

  testWidgets('lists the counters with their columns', (tester) async {
    await pump(tester);

    expect(find.text('Daily counters'), findsWidgets);
    expect(find.text('Event view'), findsOneWidget);
    expect(find.text('Attendance'), findsOneWidget);
    expect(find.text('iOS'), findsNWidgets(2));
    expect(find.text('1.2.0'), findsNWidgets(2));
    expect(find.text('event_page'), findsNWidgets(2));
    expect(find.text('Sport'), findsWidgets);
    expect(find.text('Public'), findsNWidgets(2));
    expect(find.text('777'), findsOneWidget);
  });

  testWidgets('reloads the funnel with the platform filter', (tester) async {
    await pump(tester);
    clearInteractions(getFunnel);

    await tester.tap(find.byType(KezinSelectField<AnalyticsPlatform>).first);
    await settle(tester);
    await tester.tap(find.text('Web').last);
    await settle(tester);

    final params =
        verify(() => getFunnel(captureAny())).captured.single
            as GetFunnelParams;
    expect(params.filters.platform, AnalyticsPlatform.web);
  });

  testWidgets('sorting by count asks for it, and again flips the direction', (
    tester,
  ) async {
    await pump(tester);
    clearInteractions(listCounters);

    await tester.tap(find.text('Count'));
    await settle(tester);
    await tester.tap(find.text('Count'));
    await settle(tester);

    final calls = verify(
      () => listCounters(captureAny()),
    ).captured.cast<ListCountersParams>();
    expect(calls.map((c) => c.sortKey), [
      CounterSortKey.count,
      CounterSortKey.count,
    ]);
    expect(calls.map((c) => c.ascending), [false, true]);
  });

  testWidgets('has no column that identifies a person or a device', (
    tester,
  ) async {
    await pump(tester);

    final labels = [
      for (final table in tester.widgetList<KezinTable<Counter>>(
        find.byType(KezinTable<Counter>),
      ))
        for (final column in table.columns) column.label,
    ];

    expect(labels, [
      'Day',
      'Event name',
      'Platform',
      'App version',
      'Screen',
      'Category',
      'Event type',
      'Count',
    ]);
    expect(
      labels.where(
        (label) => RegExp(
          'phone|user|profile|device|session|e-?mail',
          caseSensitive: false,
        ).hasMatch(label),
      ),
      isEmpty,
    );
    expect(find.textContaining('Export'), findsNothing);
  });

  testWidgets('shows empty states for a period with no counters', (
    tester,
  ) async {
    when(
      () => getFunnel(any()),
    ).thenAnswer((_) async => Right(_funnel(days: [])));
    when(() => listCounters(any())).thenAnswer(
      (_) async => Right(_counters([])),
    );

    await pump(tester);

    expect(find.text('No counters in this period'), findsNWidgets(2));
  });

  testWidgets('shows the message of ANALYTICS_RANGE_INVALID', (tester) async {
    when(() => getFunnel(any())).thenAnswer(
      (_) async => Left(apiFailure(422, 'ANALYTICS_RANGE_INVALID')),
    );
    when(() => listCounters(any())).thenAnswer(
      (_) async => Left(apiFailure(422, 'ANALYTICS_RANGE_INVALID')),
    );

    await pump(tester);

    expect(find.textContaining('The period is not valid'), findsWidgets);
    expect(find.text('Total for the period'), findsNothing);
  });

  testWidgets('a 403 shows "Not available for your role"', (tester) async {
    when(
      () => getFunnel(any()),
    ).thenAnswer((_) async => Left(apiFailure(403, 'FORBIDDEN')));

    await pump(tester);

    expect(find.text('Not available for your role'), findsOneWidget);
  });
}
