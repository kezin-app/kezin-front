import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/common/config/constants/admin_moderation_navigation_paths.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_assignee_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_page.dart';
import 'package:admin_moderation/src/features/queue/domain/usecases/find_case_by_number_use_case.dart';
import 'package:admin_moderation/src/features/queue/domain/usecases/get_queue_use_case.dart';
import 'package:admin_moderation/src/features/queue/presentation/blocs/case_search/case_search_bloc.dart';
import 'package:admin_moderation/src/features/queue/presentation/blocs/queue/queue_bloc.dart';
import 'package:admin_moderation/src/features/queue/presentation/widgets/queue_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/queue_fixtures.dart';

class _MockUseCase extends Mock implements GetQueueUseCase {}

class _MockFind extends Mock implements FindCaseByNumberUseCase {}

void main() {
  late _MockUseCase useCase;
  late List<String> opened;

  setUpAll(
    () => registerFallbackValue(const GetQueueParams(filter: QueueFilter.none)),
  );

  setUp(() {
    useCase = _MockUseCase();
    opened = [];
  });

  void answer(Either<Failure, QueuePage> result) =>
      when(() => useCase(any())).thenAnswer((_) async => result);

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = QueueBloc(useCase, now: () => fixtureNow)
      ..add(const QueueStartedEvent());
    addTearDown(bloc.close);
    final search = CaseSearchBloc(_MockFind());
    addTearDown(search.close);
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: AdminPathOpener(opened.add),
        child: MaterialApp(
          theme: KezinTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            AdminModerationLocalizations.delegate,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: AdminModerationLocalizations.supportedLocales,
          home: Scaffold(
            body: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: bloc),
                BlocProvider.value(value: search),
              ],
              child: const QueueView(),
            ),
          ),
        ),
      ),
    );
    await _settle(tester);
  }

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    answer(
      Right(
        queuePage([
          queueItem('1', legalIn: const Duration(days: -2), overdue: true),
          queueItem('2', alerted: true, legalIn: const Duration(days: 1)),
          queueItem('3'),
        ]),
      ),
    );
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('shows the server order with the overdue item on top', (
    tester,
  ) async {
    answer(
      Right(
        queuePage([
          queueItem(
            '1',
            legalIn: const Duration(days: -2),
            overdue: true,
          ),
          queueItem('2', alerted: true, legalIn: const Duration(days: 1)),
          queueItem('3'),
        ]),
      ),
    );
    await pump(tester);

    final order = [
      for (final id in ['1', '2', '3'])
        tester.getTopLeft(find.text('C-$id')).dy,
    ];
    expect(order, [...order]..sort());
    verify(
      () => useCase(const GetQueueParams(filter: QueueFilter.none)),
    ).called(1);
  });

  testWidgets('a role that may register a case sees the button', (
    tester,
  ) async {
    answer(Right(queuePage([queueItem('1')], canRegister: true)));
    await pump(tester);

    expect(find.text('Register a case'), findsOneWidget);
  });

  testWidgets('Support gets no button to register a case', (tester) async {
    answer(Right(queuePage([queueItem('1')])));
    await pump(tester);

    expect(find.text('Register a case'), findsNothing);
  });

  testWidgets('marks the overdue row and the 80 % item in words', (
    tester,
  ) async {
    answer(
      Right(
        queuePage([
          queueItem('1', legalIn: const Duration(days: -2), overdue: true),
          queueItem('2', alerted: true),
          queueItem('3'),
        ]),
      ),
    );
    await pump(tester);

    expect(find.text('Overdue'), findsOneWidget);
    expect(find.text('2 days overdue'), findsOneWidget);
    expect(find.text('80 % of the time used'), findsOneWidget);
    final scheme = KezinTheme.light().colorScheme;
    expect(tester.widget<Text>(find.text('C-1')).style?.color, scheme.error);
    expect(
      tester.widget<Text>(find.text('C-3')).style?.color,
      scheme.onSurface,
    );
  });

  testWidgets('refreshes the relative deadline texts every minute', (
    tester,
  ) async {
    answer(Right(queuePage([queueItem('3')])));
    await pump(tester);
    expect(find.text('in 4 days'), findsOneWidget);

    // The loaded time is fixed in the fixture; the tick reads the clock.
    await tester.pump(const Duration(seconds: 61));

    expect(find.text('in 4 days'), findsNothing);
  });

  testWidgets('shows the empty state', (tester) async {
    answer(Right(queuePage(const [])));
    await pump(tester);
    expect(find.text('The queue is empty'), findsOneWidget);
  });

  testWidgets('shows the error state with a retry that reloads', (
    tester,
  ) async {
    answer(const Left(RequestFailedFailure(source: 'test')));
    await pump(tester);
    expect(find.text('Could not load the queue'), findsOneWidget);

    answer(Right(queuePage([queueItem('1')])));
    await tester.tap(find.text('Try again'));
    await _settle(tester);
    expect(find.text('C-1'), findsOneWidget);
    expect(find.text('Could not load the queue'), findsNothing);
  });

  testWidgets('shows its own no-network state with a retry', (tester) async {
    answer(const Left(NoConnectionFailure(source: 'test')));
    await pump(tester);
    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('a 403 is the normal "not available" state, not a crash', (
    tester,
  ) async {
    answer(
      const Left(
        RequestFailedFailure(
          source: 'test',
          details: FailureDetails(statusCode: 403),
        ),
      ),
    );
    await pump(tester);
    expect(find.byType(AdminNotAvailableState), findsOneWidget);
    expect(find.byType(KezinQueueTable), findsNothing);
  });

  testWidgets('filters reload the queue with the chosen parameters', (
    tester,
  ) async {
    answer(Right(queuePage([queueItem('1')])));
    await pump(tester);

    await tester.tap(find.widgetWithText(KezinButton, 'Filters'));
    await _settle(tester);
    expect(find.byType(KezinDesktopFilterPanel), findsOneWidget);

    await tester.tap(find.text('Case group'));
    await tester.tap(find.text('S1'));
    await tester.ensureVisible(find.text('Unassigned').last);
    await tester.tap(find.text('Unassigned').last);
    await tester.ensureVisible(find.text('Overdue only'));
    await tester.tap(find.text('Overdue only'));
    await tester.pump();
    await tester.tap(find.widgetWithText(KezinButton, 'Apply'));
    await _settle(tester);

    verify(
      () => useCase(
        const GetQueueParams(
          filter: QueueFilter(
            itemKind: QueueItemKind.caseGroup,
            severity: ReportSeverity.s1,
            assignee: QueueAssigneeFilter.unassigned,
            overdueOnly: true,
          ),
        ),
      ),
    ).called(1);
    // Apply closes the panel, so the queue is in view again.
    expect(find.byType(KezinDesktopFilterPanel), findsNothing);
    expect(find.widgetWithText(KezinButton, 'Filters (4)'), findsOneWidget);
  });

  testWidgets('opening the filters moves focus into the panel, closing '
      'returns it to the Filters button', (tester) async {
    answer(Right(queuePage([queueItem('1')])));
    await pump(tester);

    await tester.tap(find.widgetWithText(KezinButton, 'Filters'));
    await _settle(tester);
    final panel = find.byType(KezinDesktopFilterPanel);
    final inPanel = FocusManager.instance.primaryFocus?.context;
    expect(inPanel, isNotNull);
    expect(
      find.descendant(
        of: panel,
        matching: find.byWidgetPredicate(
          (widget) => widget == inPanel?.widget,
        ),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(of: panel, matching: find.byType(KezinIconButton)).first,
    );
    await _settle(tester);
    expect(panel, findsNothing);
    final back = FocusManager.instance.primaryFocus?.context;
    expect(
      find.ancestor(
        of: find.byWidgetPredicate((widget) => widget == back?.widget),
        matching: find.widgetWithText(KezinButton, 'Filters'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('severity codes are read as levels', (tester) async {
    final handle = tester.ensureSemantics();
    answer(Right(queuePage([queueItem('1')])));
    await pump(tester);
    // The S2 cell of the row.
    expect(find.bySemanticsLabel(RegExp('Severity level 2')), findsOneWidget);

    await tester.tap(find.widgetWithText(KezinButton, 'Filters'));
    await _settle(tester);
    for (var level = 1; level <= 4; level++) {
      expect(
        find.bySemanticsLabel(RegExp('Severity level $level')),
        findsWidgets,
        reason: 'S$level',
      );
    }
    handle.dispose();
  });

  testWidgets('an empty filtered result says so', (tester) async {
    answer(Right(queuePage([queueItem('1')])));
    await pump(tester);
    answer(Right(queuePage(const [])));
    await tester.tap(find.widgetWithText(KezinButton, 'Filters'));
    await _settle(tester);
    await tester.ensureVisible(find.text('Overdue only'));
    await tester.pump();
    await tester.tap(find.text('Overdue only'));
    await tester.pump();
    await tester.tap(find.widgetWithText(KezinButton, 'Apply'));
    await _settle(tester);
    expect(find.text('No items match these filters.'), findsOneWidget);
  });

  testWidgets('pagination asks for the next page', (tester) async {
    answer(
      Right(queuePage([queueItem('1')], totalPages: 2, totalItems: 21)),
    );
    await pump(tester);
    expect(find.text('Page 1 of 2'), findsOneWidget);
    await tester.tap(
      find.bySemanticsLabel(RegExp('Next', caseSensitive: false)).first,
    );
    await _settle(tester);
    verify(
      () => useCase(const GetQueueParams(filter: QueueFilter.none, page: 2)),
    ).called(1);
  });

  testWidgets('opening a row opens the path of its case or group', (
    tester,
  ) async {
    answer(
      Right(
        queuePage([
          queueItem('1'),
          queueItem('2', itemKind: QueueItemKind.caseGroup, reportsCount: 3),
        ]),
      ),
    );
    await pump(tester);

    await tester.tap(find.text('Title 1'));
    await tester.pump();
    await tester.tap(find.text('Title 2'));
    await tester.pump();

    expect(opened, [
      AdminModerationPaths.caseOf('case-1'),
      AdminModerationNavigationPaths.groupOf('group-2'),
    ]);
  });

  testWidgets('"Age reviews" opens the list', (tester) async {
    answer(Right(queuePage([queueItem('1')])));
    await pump(tester);
    await tester.tap(find.text('Age reviews'));
    await tester.pump();

    expect(opened, [AdminModerationNavigationPaths.ageReviews]);
  });

  testWidgets('"Stop words" opens the list', (tester) async {
    answer(Right(queuePage([queueItem('1')])));
    await pump(tester);
    await tester.tap(find.text('Stop words'));
    await tester.pump();

    expect(opened, [AdminModerationNavigationPaths.stopWords]);
  });

  testWidgets('the table and its rows have semantics', (tester) async {
    final handle = tester.ensureSemantics();
    answer(Right(queuePage([queueItem('1')])));
    await pump(tester);
    expect(find.bySemanticsLabel('Moderation queue'), findsWidgets);
    expect(
      find.bySemanticsLabel(RegExp('Legal deadline, ')),
      findsOneWidget,
    );
    handle.dispose();
  });
}

/// Timed pumps: a snackbar or a progress line never lets `pumpAndSettle`
/// finish.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
