import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/domain/usecases/list_events_use_case.dart';
import 'package:admin_events/src/features/events/presentation/blocs/events/events_bloc.dart';
import 'package:admin_events/src/features/events/presentation/widgets/events_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/event_fixtures.dart';
import '../../../helpers/events_harness.dart';

class _MockList extends Mock implements ListEventsUseCase {}

AdminApiFailure _failure(int status, String code) => AdminApiFailure(
  source: 'test',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

void main() {
  late _MockList list;
  late AdminRouteRegistry registry;
  late List<AdminEventRouteContract> opened;

  setUpAll(() => registerFallbackValue(const ListEventsParams()));

  setUp(() {
    list = _MockList();
    opened = [];
    registry = AdminRouteRegistry()
      ..register<AdminEventRouteContract>(opened.add);
    when(() => list(any())).thenAnswer(
      (_) async => Right(
        eventPage([
          eventSummary(),
          eventSummary(
            id: 'event-2',
            title: 'Running club 5 km',
            organizer: 'Marat K.',
            postReviewFlagged: true,
            reviewDueAt: fixtureNow.add(const Duration(hours: 30)),
          ),
          eventSummary(
            id: 'event-3',
            title: 'Language exchange evening',
            kind: EventKind.private,
            state: EventLifecycle.underReview,
            alwaysReview: true,
          ),
        ]),
      ),
    );
  });

  Future<void> pump(WidgetTester tester) async {
    final bloc = EventsBloc(list, now: () => fixtureNow)
      ..add(const EventsStartedEvent());
    addTearDown(bloc.close);
    await pumpEventsScreen(
      tester,
      registry: registry,
      providers: [BlocProvider<EventsBloc>.value(value: bloc)],
      child: const EventsView(),
    );
  }

  testWidgets('lists title, Organizer, state, flags and review deadline', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Events'), findsWidgets);
    expect(find.text('Board games at the cafe'), findsOneWidget);
    expect(find.text('Marat K.'), findsOneWidget);
    expect(find.text('Under review'), findsNothing);
    expect(find.text('In review'), findsOneWidget);
    expect(find.text('Always reviewed'), findsOneWidget);
    expect(find.text('Flagged after publication'), findsOneWidget);
    expect(find.text('Private'), findsOneWidget);
    // A review deadline is the server's date; none shows a dash.
    expect(find.textContaining('Dec 2, 2026'), findsWidgets);
  });

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('a row opens the staff card of its event', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Running club 5 km'));
    await settle(tester);

    expect(opened.single.eventId, 'event-2');
    expect(opened.single.caseId, isNull);
  });

  testWidgets('searching sends the text and goes back to the first page', (
    tester,
  ) async {
    await pump(tester);

    await tester.enterText(find.byType(EditableText).first, 'yoga');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);

    verify(
      () => list(
        const ListEventsParams(filter: EventFilter(query: 'yoga')),
      ),
    ).called(1);
  });

  testWidgets('a sortable header sorts by review due time, soonest first', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('Review due'));
    await settle(tester);

    verify(
      () => list(
        const ListEventsParams(
          filter: EventFilter(
            sortKey: EventSortKey.reviewDueAt,
            ascending: true,
          ),
        ),
      ),
    ).called(1);
  });

  testWidgets('the filter panel narrows by state and flag on Apply only', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.widgetWithText(KezinButton, 'Filters'));
    await settle(tester);
    expect(find.byType(KezinDesktopFilterPanel), findsOneWidget);
    await tester.tap(find.widgetWithText(KezinChoiceChip, 'Hidden'));
    await tester.tap(find.text('Flagged after publication').last);
    await settle(tester);
    // Nothing is sent before Apply.
    verify(() => list(any())).called(1);

    await tester.tap(find.widgetWithText(KezinButton, 'Apply'));
    await settle(tester);

    verify(
      () => list(
        const ListEventsParams(
          filter: EventFilter(
            state: EventLifecycle.hidden,
            postReviewFlagged: true,
          ),
        ),
      ),
    ).called(1);
    expect(find.text('Filters (2)'), findsOneWidget);
  });

  testWidgets('a 403 shows "Not available for your role"', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => Left(_failure(403, 'FORBIDDEN')),
    );
    await pump(tester);

    expect(find.byType(AdminNotAvailableState), findsOneWidget);
    expect(find.byType(KezinTable<EventSummary>), findsNothing);
  });

  testWidgets('a failure shows the table error with a retry', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => Left(_failure(500, 'INTERNAL')),
    );
    await pump(tester);

    expect(find.text('Events did not load'), findsOneWidget);
    when(() => list(any()))
        .thenAnswer((_) async => Right(eventPage([eventSummary()])));
    await tester.tap(find.widgetWithText(KezinButton, 'Try again'));
    await settle(tester);

    expect(find.text('Board games at the cafe'), findsOneWidget);
  });

  testWidgets('no match for the search says so', (tester) async {
    when(() => list(any())).thenAnswer((_) async => Right(eventPage([])));
    await pump(tester);

    expect(find.text('No events'), findsOneWidget);
  });

  testWidgets('the Russian interface writes the states in Russian', (
    tester,
  ) async {
    final bloc = EventsBloc(list, now: () => fixtureNow)
      ..add(const EventsStartedEvent());
    addTearDown(bloc.close);
    await pumpEventsScreen(
      tester,
      locale: const Locale('ru'),
      providers: [BlocProvider<EventsBloc>.value(value: bloc)],
      child: const EventsView(),
    );

    expect(find.text('События'), findsWidgets);
    expect(find.text('На проверке'), findsOneWidget);
  });
}
