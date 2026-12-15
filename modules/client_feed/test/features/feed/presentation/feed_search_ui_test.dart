// The search screen (BRQ-03 S4, A4, A7, R2, R7, AC6, AC7), opened from the
// feed: a guest and a signed-in user alike (BRQ-03 4.2), real blocs, use
// cases and repositories over the fake server.
import 'package:client_feed/client_feed.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_search_entry.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_search_screen.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/feed_ui_harness.dart';

const _viewers = [ClientViewer.guest, ClientViewer.signedIn()];

FakeFeedRemoteDataSource get _feed => sl<FakeFeedRemoteDataSource>();

Finder _field() => find.descendant(
  of: find.byType(KezinSearchBar),
  matching: find.byType(EditableText),
);

Finder _answerButton() => find.descendant(
  of: find.byType(KezinAnswerPage),
  matching: find.byType(KezinButton),
);

List<FakeFeedEvent> _events() => [
  FakeFeedEvent(
    id: 'v1',
    title: 'Волейбол на траве',
    startAt: feedStart(),
  ),
  FakeFeedEvent(
    id: 'v2',
    title: 'Вечерняя игра',
    description: 'Играем в ВОЛЕЙБОЛ у реки',
    startAt: feedStart(days: 4),
  ),
  FakeFeedEvent(
    id: 'c1',
    title: 'Chess club',
    startAt: feedStart(days: 5),
    categoryId: 'cat-board-games',
    categoryName: 'Board games',
  ),
  FakeFeedEvent(
    id: 'p1',
    title: 'Private volleyball',
    description: 'волейбол',
    startAt: feedStart(days: 5),
    isPublic: false,
  ),
  FakeFeedEvent(
    id: 'x1',
    title: 'Cancelled волейбол',
    startAt: feedStart(days: 5),
    state: 'cancelled',
  ),
];

/// Opens the search screen from the feed and returns the shell.
Future<ClientTestRouter> _openSearch(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
}) async {
  final shell = await pumpFeed(tester, locale: locale, size: size);
  await tester.tap(find.byType(FeedSearchEntry));
  await settleClient(tester);
  return shell;
}

/// Types [text] into the open search field and waits for the 300 ms pause.
Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(_field(), text);
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _submit(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await settleClient(tester);
}

void main() {
  for (final viewer in _viewers) {
    group('as ${viewer.label}', () {
      testWidgets('the search bar of the feed opens the search screen', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        await _openSearch(tester);
        final l10n = await feedL10n(const Locale('en'));
        expect(_field(), findsOneWidget);
        expect(find.text(l10n.searchCancel), findsOneWidget);
        expect(
          find.text(l10n.filtersButton),
          findsNothing,
          reason: 'filters belong to the results',
        );
        expect(
          find.text(l10n.searchFrequentTitle),
          findsOneWidget,
          reason: 'BRQ-03 S4 step 1: frequent queries',
        );
      });

      testWidgets('one character asks nothing; two after the pause search '
          '(S4 step 2)', (tester) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        await _openSearch(tester);
        await _type(tester, 'в');
        await tester.pump(const Duration(milliseconds: 500));
        expect(_feed.searchRequests, isEmpty);
        await _type(tester, 'во');
        expect(
          _feed.searchRequests,
          isEmpty,
          reason: 'the pause of 300 ms has not passed',
        );
        await tester.pump(const Duration(milliseconds: 300));
        await settleClient(tester);
        expect(_feed.searchRequests.map((r) => r.text), ['во']);
      });

      testWidgets('title and description, any case; no private or cancelled '
          'event (AC6, AC7, R1, R2)', (tester) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        await _openSearch(tester, size: const Size(360, 2400));
        await _type(tester, 'волейбол');
        await tester.pump(const Duration(milliseconds: 400));
        await settleClient(tester);
        expect(find.text('Волейбол на траве'), findsOneWidget);
        expect(find.text('Вечерняя игра'), findsOneWidget);
        expect(find.text('Chess club'), findsNothing);
        expect(find.text('Private volleyball'), findsNothing);
        expect(find.text('Cancelled волейбол'), findsNothing);
        // No time-group headers in the results (the server's relevance order).
        final l10n = await feedL10n(const Locale('en'));
        expect(find.text(l10n.feedTimeGroupLater), findsNothing);
      });

      testWidgets('the exact title of a private event finds nothing (AC7)', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        await _openSearch(tester);
        await _type(tester, 'Private volleyball');
        await tester.pump(const Duration(milliseconds: 400));
        await settleClient(tester);
        final l10n = await feedL10n(const Locale('en'));
        expect(find.byType(KezinEventCard), findsNothing);
        expect(find.text(l10n.searchEmptyTitle), findsOneWidget);
      });

      testWidgets('no results: "Clear search" and no "Reset filters" while '
          'no filter is active (A4)', (tester) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        await _openSearch(tester);
        await _type(tester, 'zzz');
        await tester.pump(const Duration(milliseconds: 400));
        await settleClient(tester);
        final l10n = await feedL10n(const Locale('en'));
        expect(find.text(l10n.searchEmptyTitle), findsOneWidget);
        expect(find.text(l10n.searchClear), findsOneWidget);
        expect(find.text(l10n.feedFiltersReset), findsNothing);
        await tester.tap(find.text(l10n.searchClear));
        await settleClient(tester);
        expect(find.text(l10n.searchEmptyTitle), findsNothing);
        expect(find.text(l10n.searchFrequentTitle), findsOneWidget);
      });

      testWidgets('no results with filters: "Reset filters" too (A4)', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        await _openSearch(tester);
        tester
            .element(find.byType(KezinSearchBar))
            .read<FeedFiltersBloc>()
            .add(
              const FeedFiltersEvent.applied(FeedFilters(languages: ['en'])),
            );
        await settleClient(tester);
        await _type(tester, 'волейбол');
        await tester.pump(const Duration(milliseconds: 400));
        await settleClient(tester);
        final l10n = await feedL10n(const Locale('en'));
        expect(find.text(l10n.searchEmptyFilteredDescription), findsOneWidget);
        expect(find.text(l10n.feedFiltersReset), findsOneWidget);
        await tester.tap(find.text(l10n.feedFiltersReset));
        await settleClient(tester);
        expect(find.text(l10n.searchEmptyTitle), findsNothing);
        expect(
          _feed.searchRequests.last.languages,
          isEmpty,
          reason: 'applying filters while searching searches again',
        );
      });

      testWidgets('the active filters go with the search (S4 step 3)', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        await _openSearch(tester);
        tester
            .element(find.byType(KezinSearchBar))
            .read<FeedFiltersBloc>()
            .add(
              const FeedFiltersEvent.applied(
                FeedFilters(categoryIds: ['cat-board-games']),
              ),
            );
        await settleClient(tester);
        await _type(tester, 'chess');
        await tester.pump(const Duration(milliseconds: 400));
        await settleClient(tester);
        expect(_feed.searchRequests.last.categoryIds, ['cat-board-games']);
        expect(find.text('Chess club'), findsOneWidget);
      });

      testWidgets('the request: a guest names the device city, a user none', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        await sl<GuestChoicesStore>().finish(
          const GuestChoices(cityId: 'city-almaty'),
        );
        _feed.seed(_events());
        await _openSearch(tester);
        await _type(tester, 'chess');
        await tester.pump(const Duration(milliseconds: 400));
        await settleClient(tester);
        expect(
          _feed.searchRequests.last.cityId,
          viewer.isSignedIn ? isNull : 'city-almaty',
        );
      });

      testWidgets('a submitted query with results is remembered, removable, '
          'clearable (S4, R7)', (tester) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        await _openSearch(tester);
        await _type(tester, 'chess');
        await _submit(tester);
        final l10n = await feedL10n(const Locale('en'));
        // Back to the idle panel.
        await tester.tap(find.text(l10n.searchCancel));
        await settleClient(tester);
        await tester.tap(find.byType(FeedSearchEntry));
        await settleClient(tester);
        expect(find.text(l10n.searchRecentTitle), findsOneWidget);
        expect(find.text('chess'), findsOneWidget);
        // A recent query is searched at once.
        _feed.searchRequests.clear();
        await tester.tap(find.text('chess'));
        await settleClient(tester);
        expect(_feed.searchRequests.map((r) => r.text), ['chess']);
      });

      testWidgets('a failing search shows the error with Retry (A7, A10)', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        await _openSearch(tester);
        FakeCallControl.instance.failNext(FakeFeedRemoteDataSource.searchOp);
        await _type(tester, 'chess');
        await tester.pump(const Duration(milliseconds: 400));
        await settleClient(tester);
        final l10n = await feedL10n(const Locale('en'));
        expect(find.text(l10n.feedErrorTitle), findsOneWidget);
        await expectActionLoadsOnItsButton(
          tester,
          button: _answerButton(),
          operation: FakeFeedRemoteDataSource.searchOp,
        );
        expect(find.text('Chess club'), findsOneWidget);
      });

      testWidgets('offline: the offline state with Retry, no cache (A3)', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        await _openSearch(tester);
        FakeCallControl.instance.failNextOffline(
          FakeFeedRemoteDataSource.searchOp,
        );
        await _type(tester, 'chess');
        await tester.pump(const Duration(milliseconds: 400));
        await settleClient(tester);
        final l10n = await feedL10n(const Locale('en'));
        expect(find.text(l10n.feedOfflineTitle), findsOneWidget);
        await expectActionLoadsOnItsButton(
          tester,
          button: _answerButton(),
          operation: FakeFeedRemoteDataSource.searchOp,
          failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
        );
        expect(find.text(l10n.feedErrorTitle), findsOneWidget);
      });

      testWidgets('a guest over the limit: "Too many requests" (A7)', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        await _openSearch(tester);
        FakeCallControl.instance.failNext(
          FakeFeedRemoteDataSource.searchOp,
          statusCode: 429,
          errorCode: 'RATE_LIMITED',
        );
        await _type(tester, 'chess');
        await tester.pump(const Duration(milliseconds: 400));
        await settleClient(tester);
        final l10n = await feedL10n(const Locale('en'));
        expect(find.text(l10n.feedRateLimitedTitle), findsOneWidget);
      });

      testWidgets('the next page of results loads at the end', (tester) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seedMany(25, titlePrefix: 'Run');
        await _openSearch(tester);
        await _type(tester, 'run');
        await tester.pump(const Duration(milliseconds: 400));
        await settleClient(tester);
        final l10n = await feedL10n(const Locale('en'));
        await tester.scrollUntilVisible(
          find.text(l10n.feedEnd),
          600,
          scrollable: find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .first,
          maxScrolls: 200,
        );
        expect(_feed.searchRequests.map((r) => r.page), [1, 2]);
        expect(find.text('Run 25'), findsOneWidget);
      });

      testWidgets('a result opens the event page', (tester) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        final shell = await _openSearch(tester);
        await _type(tester, 'chess');
        await tester.pump(const Duration(milliseconds: 400));
        await settleClient(tester);
        await tester.tap(find.text('Chess club'));
        await tester.pump();
        expect(shell.pushedPaths, [ClientEventsPaths.eventPageOf('c1')]);
        // The search runs again when the page closes (NP-2).
        await tester.pump(const Duration(milliseconds: 400));
      });
    });
  }

  testWidgets('a guest taps Save on a result: the wall with the save action', (
    tester,
  ) async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    _feed.seed(_events());
    final shell = await _openSearch(tester);
    await _type(tester, 'chess');
    await tester.pump(const Duration(milliseconds: 400));
    await settleClient(tester);
    await tester.tap(find.byType(KezinToggleIconButton));
    await tester.pump();
    expect(shell.authWallRequested, isTrue);
    final intent = shell.pendingIntents.single as PendingAction;
    expect(intent.type, PendingAction.saveEventType);
    expect(intent.eventId, 'c1');
    expect(sl<FakeEventSaver>().requests, isEmpty);
  });

  testWidgets('a frequent query is searched as text and leaves the feed '
      'filters alone (S4 step 1)', (tester) async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    _feed.seed(_events());
    await _openSearch(tester, locale: const Locale('ru'));
    final l10n = await feedL10n(const Locale('ru'));
    await tester.tap(find.text(l10n.searchFrequentVolleyball));
    await settleClient(tester);
    expect(
      tester.widget<EditableText>(_field()).controller.text,
      l10n.searchFrequentVolleyball,
    );
    expect(_feed.searchRequests.map((r) => r.text), [
      l10n.searchFrequentVolleyball,
    ]);
    expect(find.text('Волейбол на траве'), findsOneWidget);
    expect(find.text(l10n.filtersButton), findsOneWidget);

    await tester.tap(find.text(l10n.searchCancel));
    await settleClient(tester);
    expect(find.byType(FeedSearchScreen), findsNothing);
    expect(
      tester
          .element(find.byType(FeedSearchEntry))
          .read<FeedFiltersBloc>()
          .state
          .filters,
      FeedFilters.empty,
    );
  });

  testWidgets('the search screen in ru has its texts', (tester) async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    _feed.seed(_events());
    await _openSearch(tester, locale: const Locale('ru'));
    final l10n = await feedL10n(const Locale('ru'));
    expect(find.text(l10n.searchFrequentTitle), findsOneWidget);
    await _type(tester, 'zzz');
    await tester.pump(const Duration(milliseconds: 400));
    await settleClient(tester);
    expect(find.text(l10n.searchEmptyTitle), findsOneWidget);
    expect(find.text(l10n.searchClear), findsOneWidget);
  });

  group('layout', () {
    testClientLayouts('the search screen with results', (tester, layout) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      _feed.seed([
        FakeFeedEvent(
          id: 'long',
          title:
              'Очень длинное название встречи, которое не помещается в одну '
              'строку на узком экране телефона',
          description: 'волейбол',
          startAt: feedStart(),
          restrictionLabel: 'Только для женщин 18–35',
          organizerName: 'Организатор с очень длинным именем и фамилией',
          organizerCommercial: true,
          districtName: 'Бостандыкский район',
          locationLabel: 'Парк имени Первого Президента Республики Казахстан',
        ),
      ]);
      await layout.pump(
        tester,
        routes: feedTestRoutes,
        path: feedTestPath,
      );
      await tester.tap(find.byType(FeedSearchEntry));
      await settleClient(tester);
      await _type(tester, 'волейбол');
      await tester.pump(const Duration(milliseconds: 400));
      await settleClient(tester);
      expect(find.byType(KezinEventCard), findsOneWidget);
    });
  });
}
