import 'package:admin_analytics/src/common/domain/entities/analytics_access.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_csv.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/features/user_counts/domain/entities/kz_user_count_summary.dart';
import 'package:admin_analytics/src/features/user_counts/domain/usecases/export_kz_user_counts_use_case.dart';
import 'package:admin_analytics/src/features/user_counts/domain/usecases/get_kz_user_count_summary_use_case.dart';
import 'package:admin_analytics/src/features/user_counts/domain/usecases/list_kz_user_counts_use_case.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/blocs/daily_counts/kz_daily_counts_bloc.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/blocs/summary/kz_user_count_summary_bloc.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/blocs/user_counts_export/kz_user_counts_export_bloc.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/widgets/user_counts_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/analytics_fixtures.dart';

class _MockSummary extends Mock implements GetKzUserCountSummaryUseCase {}

class _MockList extends Mock implements ListKzUserCountsUseCase {}

class _MockExport extends Mock implements ExportKzUserCountsUseCase {}

final _period = AnalyticsPeriod.lastDays(DateTime(2026, 11, 27), 31);

void main() {
  late _MockSummary getSummary;
  late _MockList listCounts;
  late _MockExport export;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(ListKzUserCountsParams(period: _period));
    registerFallbackValue(_period);
  });

  setUp(() {
    getSummary = _MockSummary();
    listCounts = _MockList();
    export = _MockExport();
    when(() => getSummary(any())).thenAnswer(
      (_) async => Right(
        KzUserCountOverview(
          summary: kzSummary(),
          access: const AnalyticsAccess.full(),
        ),
      ),
    );
    when(() => listCounts(any())).thenAnswer(
      (_) async => const Right(
        KzDailyCountPage(
          items: [
            KzDailyCount(day: '2026-11-26', count: 63250),
            KzDailyCount(day: '2026-11-25', count: 62900),
          ],
          page: 1,
          totalPages: 1,
          totalItems: 2,
        ),
      ),
    );
    when(() => export(any())).thenAnswer(
      (_) async => const Right(AnalyticsCsv(fileName: 'f.csv', content: 'c')),
    );
  });

  Future<void> pump(WidgetTester tester) async {
    useDesktopWindow(tester);
    final summary = KzUserCountSummaryBloc(getSummary)
      ..add(const KzUserCountSummaryStartedEvent());
    addTearDown(summary.close);
    final daily = KzDailyCountsBloc(listCounts, now: () => fixtureNow)
      ..add(const KzDailyCountsStartedEvent());
    addTearDown(daily.close);
    final exports = KzUserCountsExportBloc(export);
    addTearDown(exports.close);
    await tester.pumpWidget(
      analyticsApp(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: summary),
            BlocProvider.value(value: daily),
            BlocProvider.value(value: exports),
          ],
          child: const UserCountsView(),
        ),
      ),
    );
    await settle(tester);
  }

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('shows the summary of the regulator dashboard', (tester) async {
    await pump(tester);

    expect(find.text('Users from Kazakhstan'), findsWidgets);
    expect(find.text('Average daily users, October 2026'), findsOneWidget);
    expect(find.text('62,400'), findsOneWidget);
    expect(
      find.text('Average monthly users, last 6 months'),
      findsOneWidget,
    );
    expect(find.text('112,300'), findsOneWidget);
    expect(find.text('Latest daily count, Nov 26, 2026'), findsOneWidget);
    expect(find.text('63,250'), findsWidgets);
    expect(find.text('Method version: kz-v1'), findsOneWidget);
    expect(find.text('Close to the legal-representative duty'), findsNothing);
  });

  testWidgets('labels the guest figure as an estimate', (tester) async {
    await pump(tester);

    expect(
      find.text('Guests per day, last month (estimate by device)'),
      findsOneWidget,
    );
    expect(find.text('11,200'), findsOneWidget);
  });

  testWidgets('shows the early warning when the server says so', (
    tester,
  ) async {
    when(() => getSummary(any())).thenAnswer(
      (_) async => Right(
        KzUserCountOverview(
          summary: kzSummary(exceeded: true),
          access: const AnalyticsAccess.full(),
        ),
      ),
    );

    await pump(tester);

    expect(find.text('Close to the legal-representative duty'), findsOneWidget);
    expect(find.textContaining('above 80,000'), findsOneWidget);
  });

  testWidgets('lists the count of each day', (tester) async {
    await pump(tester);

    expect(find.text('Daily counts'), findsWidgets);
    expect(find.text('63,250'), findsNWidgets(2));
    expect(find.text('62,900'), findsOneWidget);
    final labels = [
      for (final table in tester.widgetList<KezinTable<KzDailyCount>>(
        find.byType(KezinTable<KzDailyCount>),
      ))
        for (final column in table.columns) column.label,
    ];
    expect(labels, ['Day', 'Users']);
  });

  testWidgets('exports the period on screen', (tester) async {
    await pump(tester);

    final button = find.bySemanticsLabel(
      'Export the daily counts of users from Kazakhstan as CSV',
    );
    await tester.ensureVisible(button.first);
    await tester.tap(button.first);
    await settle(tester);

    final period =
        verify(() => export(captureAny())).captured.single as AnalyticsPeriod;
    expect(period.fromParam, '2026-10-28');
    expect(period.toParam, '2026-11-27');
    expect(find.text('The CSV file is downloading.'), findsOneWidget);
  });

  testWidgets('a failed export says so', (tester) async {
    when(() => export(any())).thenAnswer(
      (_) async => Left(apiFailure(422, 'ANALYTICS_RANGE_INVALID')),
    );
    await pump(tester);

    final button = find.bySemanticsLabel(
      'Export the daily counts of users from Kazakhstan as CSV',
    );
    await tester.ensureVisible(button.first);
    await tester.tap(button.first);
    await settle(tester);

    expect(find.textContaining('The period is not valid'), findsOneWidget);
  });

  testWidgets('shows the message of ANALYTICS_RANGE_INVALID in the list', (
    tester,
  ) async {
    when(() => listCounts(any())).thenAnswer(
      (_) async => Left(apiFailure(422, 'ANALYTICS_RANGE_INVALID')),
    );

    await pump(tester);

    expect(find.textContaining('The period is not valid'), findsOneWidget);
  });

  testWidgets('a 403 shows "Not available for your role"', (tester) async {
    when(
      () => getSummary(any()),
    ).thenAnswer((_) async => Left(apiFailure(403, 'FORBIDDEN')));

    await pump(tester);

    expect(find.text('Not available for your role'), findsOneWidget);
    expect(find.text('Daily counts'), findsNothing);
  });
}
