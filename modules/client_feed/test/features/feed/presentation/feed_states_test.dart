// The states of the feed (BRQ-03 S1, S5, A3, A7, A9-A12, AC8, AC13): first
// load, empty, filtered-empty, error with Retry, offline with and without a
// cache, rate limit, the next page (loading, failing, the end), pull to
// refresh that fails and keeps the list, few events and the empty city. A
// guest and a signed-in user alike (BRQ-03 4.2).
import 'package:client_feed/client_feed.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/popular_places/presentation/widgets/popular_places_section.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/feed_ui_harness.dart';

const _viewers = [ClientViewer.guest, ClientViewer.signedIn()];

/// A phone tall enough to build a few cards at once.
const _tall = Size(360, 4000);

Finder _answerButton() => find.descendant(
  of: find.byType(KezinAnswerPage),
  matching: find.byType(KezinButton),
);

Finder _cards() => find.byType(KezinEventCard);

FakeFeedRemoteDataSource get _feed => sl<FakeFeedRemoteDataSource>();

/// Scrolls the list until [finder] is built.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    600,
    scrollable: find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first,
    maxScrolls: 200,
  );
  await tester.pump();
}

/// The pull gesture of the refresh indicator: a drag in steps, as a finger.
Future<void> _pullToRefresh(WidgetTester tester) async {
  final gesture = await tester.startGesture(
    tester.getTopLeft(find.byType(CustomScrollView)) + const Offset(180, 300),
  );
  for (var i = 0; i < 4; i++) {
    await gesture.moveBy(const Offset(0, 100));
    await tester.pump();
  }
  await gesture.up();
  await tester.pump();
}

/// The filters the feed holds now, applied through the feed's own bloc as
/// the filter sheet does.
void _applyFilters(WidgetTester tester, FeedFilters filters) {
  tester
      .element(find.byType(KezinEventCard).first)
      .read<FeedFiltersBloc>()
      .add(FeedFiltersEvent.applied(filters));
}

void main() {
  for (final viewer in _viewers) {
    group('as ${viewer.label}', () {
      Future<ClientTestRouter> pump(WidgetTester tester) =>
          pumpFeed(tester, size: _tall);

      testWidgets('first load shows the loading state, then the cards', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seedMany(3);
        FakeCallControl.instance.hold(FakeFeedRemoteDataSource.listOp);
        await pumpFeed(tester, size: _tall);
        final l10n = await feedL10n(const Locale('en'));
        expect(find.text(l10n.feedLoadingTitle), findsOneWidget);
        expect(_cards(), findsNothing);
        FakeCallControl.instance.release(FakeFeedRemoteDataSource.listOp);
        await settleClient(tester);
        expect(find.text(l10n.feedLoadingTitle), findsNothing);
        expect(_cards(), findsNWidgets(3));
      });

      testWidgets('a server error shows the error state, Retry reloads', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seedMany(3);
        FakeCallControl.instance.failNext(FakeFeedRemoteDataSource.listOp);
        await pumpFeed(tester, size: _tall);
        final l10n = await feedL10n(const Locale('en'));
        expect(find.text(l10n.feedErrorTitle), findsOneWidget, reason: 'A10');
        expect(_cards(), findsNothing);
        await expectActionLoadsOnItsButton(
          tester,
          button: _answerButton(),
          operation: FakeFeedRemoteDataSource.listOp,
        );
        expect(_cards(), findsNWidgets(3));
      });

      testWidgets('a Retry that fails again keeps the error state', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seedMany(3);
        FakeCallControl.instance.failNext(FakeFeedRemoteDataSource.listOp);
        await pumpFeed(tester);
        await expectActionLoadsOnItsButton(
          tester,
          button: _answerButton(),
          operation: FakeFeedRemoteDataSource.listOp,
          failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
        );
        final l10n = await feedL10n(const Locale('en'));
        expect(find.text(l10n.feedErrorTitle), findsOneWidget);
        expect(_cards(), findsNothing);
      });

      testWidgets(
        'offline without a cache: the offline state with Retry (A3)',
        (tester) async {
          final env = await ClientFakeEnvironment.create(viewer: viewer);
          addTearDown(env.dispose);
          _feed.seedMany(3);
          FakeCallControl.instance.failNextOffline(
            FakeFeedRemoteDataSource.listOp,
          );
          await pumpFeed(tester, size: _tall);
          final l10n = await feedL10n(const Locale('en'));
          expect(find.text(l10n.feedOfflineTitle), findsOneWidget);
          expect(find.text(l10n.feedRetry), findsOneWidget);
          await expectActionLoadsOnItsButton(
            tester,
            button: _answerButton(),
            operation: FakeFeedRemoteDataSource.listOp,
          );
          expect(_cards(), findsNWidgets(3));
        },
      );

      testWidgets('offline with a cache: the cached feed and an offline banner '
          '(A3)', (tester) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seedMany(3);
        await pumpFeed(tester, size: _tall);
        expect(_cards(), findsNWidgets(3));
        // The next start has no network.
        FakeCallControl.instance.failNextOffline(
          FakeFeedRemoteDataSource.listOp,
        );
        await pumpFeed(tester, size: _tall);
        final l10n = await feedL10n(const Locale('en'));
        expect(_cards(), findsNWidgets(3), reason: 'the cached first page');
        expect(find.text(l10n.feedOfflineBanner), findsOneWidget);
        expect(find.text(l10n.feedOfflineTitle), findsNothing);
        // Retry on the banner reloads and the banner goes.
        await tester.tap(find.text(l10n.feedRetry));
        await settleClient(tester);
        expect(find.text(l10n.feedOfflineBanner), findsNothing);
        expect(_cards(), findsNWidgets(3));
      });

      testWidgets('a guest-limit 429 says "Too many requests" (A7)', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seedMany(3);
        FakeCallControl.instance.failNext(
          FakeFeedRemoteDataSource.listOp,
          statusCode: 429,
          errorCode: 'RATE_LIMITED',
        );
        await pumpFeed(tester, size: _tall);
        final l10n = await feedL10n(const Locale('en'));
        expect(find.text(l10n.feedRateLimitedTitle), findsOneWidget);
        expect(find.text(l10n.feedRateLimitedDescription), findsOneWidget);
        await expectActionLoadsOnItsButton(
          tester,
          button: _answerButton(),
          operation: FakeFeedRemoteDataSource.listOp,
        );
        expect(_cards(), findsNWidgets(3));
      });

      testWidgets(
        'the next page loads at the end, once; the end says so (A11)',
        (tester) async {
          final env = await ClientFakeEnvironment.create(viewer: viewer);
          addTearDown(env.dispose);
          _feed.seedMany(25);
          FakeCallControl.instance.hold(FakeFeedRemoteDataSource.listOp);
          await pump(tester);
          FakeCallControl.instance.release(FakeFeedRemoteDataSource.listOp);
          await settleClient(tester);
          final l10n = await feedL10n(const Locale('en'));
          expect(
            _feed.listRequests.map((r) => r.page),
            [1],
            reason: 'pages of 20: one request until the end is near',
          );
          // The end of page 1: the footer spinner asks for page 2, once.
          FakeCallControl.instance.hold(FakeFeedRemoteDataSource.listOp);
          await _scrollTo(tester, find.byType(KezinProgress));
          await tester.pump(const Duration(milliseconds: 100));
          expect(_feed.listRequests.map((r) => r.page), [1, 2]);
          expect(find.byType(KezinProgress), findsOneWidget);
          FakeCallControl.instance.release(FakeFeedRemoteDataSource.listOp);
          await settleClient(tester);
          await _scrollTo(tester, find.text(l10n.feedEnd));
          expect(find.text('Event 25'), findsOneWidget);
          expect(
            find.text(l10n.feedCreateEvent),
            findsOneWidget,
            reason: 'BRQ-03 A11: the end offers "Create an event"',
          );
          expect(_feed.listRequests.map((r) => r.page), [1, 2]);
        },
      );

      testWidgets('a failing next page keeps the cards and offers Retry', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seedMany(25);
        await pumpFeed(tester);
        final l10n = await feedL10n(const Locale('en'));
        FakeCallControl.instance.failNext(FakeFeedRemoteDataSource.listOp);
        await _scrollTo(tester, find.text(l10n.feedLoadMoreFailed));
        expect(find.text('Event 20'), findsOneWidget);
        expect(find.byType(KezinProgress), findsNothing);
        await tester.tap(find.text(l10n.feedRetry));
        await settleClient(tester);
        await _scrollTo(tester, find.text(l10n.feedEnd));
        expect(find.text('Event 25'), findsOneWidget);
        expect(find.text(l10n.feedLoadMoreFailed), findsNothing);
      });

      testWidgets('pull to refresh that fails keeps the list and says so', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seedMany(2);
        // A phone the list scrolls on: the pull needs a scrollable list.
        await pumpFeed(tester);
        final l10n = await feedL10n(const Locale('en'));
        FakeCallControl.instance.failNext(FakeFeedRemoteDataSource.listOp);
        await _pullToRefresh(tester);
        await settleClient(tester);
        await _scrollTo(tester, find.text(l10n.feedRefreshFailed));
        expect(find.text('Event 1'), findsOneWidget, reason: 'content stays');
        expect(find.text(l10n.feedRefreshFailed), findsOneWidget);
        expect(find.text(l10n.feedErrorTitle), findsNothing);
      });

      testWidgets('pull to refresh replaces the list', (tester) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seedMany(3);
        await pumpFeed(tester);
        _feed.seedMany(2, titlePrefix: 'Fresh');
        await _pullToRefresh(tester);
        await settleClient(tester);
        await _scrollTo(tester, find.text('Fresh 1'));
        expect(find.text('Fresh 1'), findsOneWidget);
        expect(find.text('Event 1'), findsNothing);
      });

      testWidgets('2 events: both shown with the block below (S5, AC8)', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seedMany(2);
        final shell = await pump(tester);
        final l10n = await feedL10n(const Locale('en'));
        expect(_cards(), findsNWidgets(2));
        expect(find.text(l10n.feedFewTitle), findsOneWidget);
        expect(find.text(l10n.feedCreateEvent), findsOneWidget);
        expect(
          find.text(l10n.feedWidenFilters),
          findsNothing,
          reason: 'no filter is active: nothing to widen',
        );
        expect(find.text(l10n.feedEnd), findsNothing);
        await tester.tap(find.text(l10n.feedCreateEvent));
        await tester.pump();
        expect(shell.pushedPaths, [ClientEventsPaths.createEvent()]);
      });

      testWidgets('3 events: no "few events" block, the plain end', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seedMany(3);
        await pump(tester);
        final l10n = await feedL10n(const Locale('en'));
        expect(find.text(l10n.feedFewTitle), findsNothing);
        expect(find.text(l10n.feedEnd), findsOneWidget);
      });

      testWidgets(
        '2 events with a filter on: "Widen filters" opens the sheet',
        (tester) async {
          final env = await ClientFakeEnvironment.create(viewer: viewer);
          addTearDown(env.dispose);
          _feed.seedMany(2);
          await pump(tester);
          _applyFilters(tester, const FeedFilters(hasFreeSeats: true));
          await settleClient(tester);
          final l10n = await feedL10n(const Locale('en'));
          expect(find.text(l10n.feedWidenFilters), findsOneWidget);
          await tester.tap(find.text(l10n.feedWidenFilters));
          await settleClient(tester);
          expect(find.text(l10n.filtersSheetTitle), findsOneWidget);
        },
      );

      testWidgets('filters that match nothing: "Reset filters" (A9)', (
        tester,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seedMany(3);
        await pump(tester);
        _applyFilters(tester, const FeedFilters(languages: ['en']));
        await settleClient(tester);
        final l10n = await feedL10n(const Locale('en'));
        expect(find.text(l10n.feedFilteredEmptyTitle), findsOneWidget);
        expect(_cards(), findsNothing);
        await tester.tap(find.text(l10n.feedFiltersReset));
        await settleClient(tester);
        expect(find.text(l10n.feedFilteredEmptyTitle), findsNothing);
        expect(_cards(), findsNWidgets(3));
      });
    });
  }

  group('a city with no upcoming events (A12, AC13)', () {
    for (final viewer in _viewers) {
      for (final locale in const [Locale('en'), Locale('ru')]) {
        testWidgets(
          'popular places, "No events yet", "Be the first", '
          '${viewer.label}, ${locale.languageCode}',
          (tester) async {
            final env = await ClientFakeEnvironment.create(viewer: viewer);
            addTearDown(env.dispose);
            sl<FakePopularPlacesRemoteDataSource>().seed([
              (id: 'p1', name: 'Medeu rink', kind: 'Sport', street: 'Medeu 1'),
              (id: 'p2', name: 'Central park', kind: null, street: null),
            ]);
            final shell = await pumpFeed(tester, locale: locale);
            final l10n = await feedL10n(locale);
            expect(find.text(l10n.popularPlacesTitle), findsOneWidget);
            expect(find.text('Medeu rink'), findsOneWidget);
            expect(find.text('Central park'), findsOneWidget);
            expect(
              find.text(l10n.popularPlacesNoEvents),
              findsNWidgets(2),
              reason: 'each place says "No events yet", no count',
            );
            expect(find.text(l10n.feedBeFirstTitle), findsOneWidget);
            expect(_cards(), findsNothing);
            // The search and the filter stay (A12).
            expect(find.byType(KezinSearchBar), findsOneWidget);
            await tester.tap(find.text('Medeu rink'));
            await tester.pump();
            expect(shell.pushedPaths, [
              ClientEventsPaths.placePageOf('p1'),
            ]);
            await tester.tap(
              find.descendant(
                of: find.byType(PopularPlacesSection),
                matching: find.text(l10n.feedAll),
              ),
            );
            await tester.pump();
            expect(shell.pushedPaths.last, ClientEventsPaths.popularPlaces);
          },
        );
      }
    }

    testWidgets('the guest city goes with the places request', (tester) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      await sl<GuestChoicesStore>().finish(
        const GuestChoices(cityId: 'city-almaty'),
      );
      await pumpFeed(tester);
      expect(sl<FakePopularPlacesRemoteDataSource>().cityRequests, [
        'city-almaty',
      ]);
    });

    testWidgets('places that cannot load: "Be the first" still shows (D4)', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      FakeCallControl.instance.failNextOffline(
        FakePopularPlacesRemoteDataSource.listOp,
      );
      await pumpFeed(tester);
      final l10n = await feedL10n(const Locale('en'));
      expect(find.text(l10n.popularPlacesTitle), findsNothing);
      expect(find.text(l10n.feedBeFirstTitle), findsOneWidget);
    });

    testWidgets('no places: "Be the first" with "Create an event" alone', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      final shell = await pumpFeed(tester);
      final l10n = await feedL10n(const Locale('en'));
      expect(find.text(l10n.popularPlacesTitle), findsNothing);
      expect(find.text(l10n.feedBeFirstTitle), findsOneWidget);
      await tester.tap(find.text(l10n.feedCreateEvent));
      await tester.pump();
      expect(shell.pushedPaths, [ClientEventsPaths.createEvent()]);
    });
  });
}
