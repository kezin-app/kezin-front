// The non-personalized switch of the feed (BRQ-03 S2, R6, R7, AC3; BRQ-01
// S1.4; spec 103-4): a guest keeps the mode on the device, a signed-in user
// on the server; real blocs, use cases and repositories over the fake
// server.
import 'package:client_feed/src/features/feed/presentation/widgets/feed_end.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show CircularProgressIndicator, RefreshIndicator, SnackBar;
import 'package:shared/shared.dart';

import '../../../support/feed_ui_harness.dart';

const _guest = ClientViewer.guest;
const _member = ClientViewer.signedIn();

FakeFeedRemoteDataSource get _feed => sl<FakeFeedRemoteDataSource>();

/// The device key of a guest's mode (`FeedModeRepositoryImpl.guestModeKey`).
const _guestModeKey = 'guest_feed_mode';

/// A music event first by time, a sport event later.
List<FakeFeedEvent> _events() => [
  FakeFeedEvent(
    id: 'music',
    title: 'Music night',
    startAt: feedStart(),
    categoryId: 'cat-music',
    categoryName: 'Music',
  ),
  FakeFeedEvent(
    id: 'run',
    title: 'Morning run',
    startAt: feedStart(days: 5),
  ),
];

Finder _switchRow() => find.byType(KezinSettingsRow);

/// Sets the stored non-personalized mode of [viewer], before the feed opens.
Future<void> _storeNonPersonalized(ClientViewer viewer) async {
  if (viewer.isSignedIn) {
    sl<FakeFeedModeRemoteDataSource>().mode = 'non_personalized';
  } else {
    await sl<LocalStorage>().write(
      key: _guestModeKey,
      value: 'non_personalized',
    );
  }
}

/// The switch sits at the end of the feed (BRQ-03 S2): scroll to it.
Future<void> _toSwitch(WidgetTester tester) =>
    scrollFeedTo(tester, _switchRow());

/// The end of the feed, where the switch would be.
Future<void> _toEnd(WidgetTester tester) =>
    scrollFeedTo(tester, find.byType(FeedEnd));

bool _on(WidgetTester tester) =>
    tester.widget<KezinSettingsRow>(_switchRow()).selected;

void main() {
  for (final viewer in [_guest, _member]) {
    group('as ${viewer.label}', () {
      Future<void> start(
        WidgetTester tester, {
        bool nonPersonalized = true,
        Locale locale = const Locale('en'),
      }) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        if (nonPersonalized) await _storeNonPersonalized(viewer);
        await pumpFeed(tester, locale: locale, size: const Size(360, 1600));
        if (nonPersonalized || !viewer.isSignedIn) {
          await _toSwitch(tester);
        } else {
          await _toEnd(tester);
        }
      }

      for (final locale in const [Locale('en'), Locale('ru')]) {
        testWidgets(
          'while the mode is on the switch shows on, ${locale.languageCode}',
          (
            tester,
          ) async {
            await start(tester, locale: locale);
            final l10n = await feedL10n(locale);
            expect(find.text(l10n.feedModeTitle), findsOneWidget);
            expect(find.text(l10n.feedModeDescription), findsOneWidget);
            expect(_on(tester), isTrue);
          },
        );
      }

      testWidgets('while personalized there is no banner, and the switch '
          'shows, off, only for a guest', (tester) async {
        await start(tester, nonPersonalized: false);
        final l10n = await feedL10n(const Locale('en'));
        if (viewer.isSignedIn) {
          expect(_switchRow(), findsNothing);
        } else {
          expect(find.text(l10n.feedModeTitle), findsOneWidget);
          expect(_on(tester), isFalse);
        }
        expect(find.text(l10n.feedModeBannerTitle), findsNothing);
        expect(
          _feed.listRequests.last.mode,
          viewer.isSignedIn ? isNull : 'personalized',
        );
      });

      testWidgets('on: the order is by start time whatever the interests, '
          'and no interests are sent (S2, R6, 4.7, AC3)', (tester) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        _feed.seed(_events());
        _feed.userInterestIds = ['cat-sport'];
        await sl<GuestChoicesStore>().finish(
          const GuestChoices(cityId: 'city-almaty', interestIds: ['cat-sport']),
        );
        await _storeNonPersonalized(viewer);
        await pumpFeed(tester, size: const Size(360, 1600));
        expect(
          tester.getTopLeft(find.text('Music night')).dy,
          lessThan(tester.getTopLeft(find.text('Morning run')).dy),
          reason: 'the earlier event first, though the interest is sport',
        );
        final request = _feed.listRequests.last;
        expect(request.rankingInterestIds, isEmpty);
        if (!viewer.isSignedIn) expect(request.mode, 'non_personalized');
      });

      testWidgets('the choice persists: a new start keeps the switch on '
          '(AC3)', (tester) async {
        await start(tester);
        await pumpFeed(tester, size: const Size(360, 1600));
        await _toSwitch(tester);
        expect(_on(tester), isTrue);
      });

      testWidgets('while on, a banner at the top says so; its action turns '
          'it off and the feed reloads in the relevance order', (tester) async {
        await start(tester);
        final l10n = await feedL10n(const Locale('en'));
        await tester.drag(find.byType(CustomScrollView), const Offset(0, 3000));
        await tester.pump();
        expect(find.text(l10n.feedModeBannerTitle), findsOneWidget);
        expect(find.text(l10n.feedModeBannerMessage), findsOneWidget);
        final before = _feed.listRequests.length;
        await tester.tap(find.text(l10n.feedModeBannerAction));
        await settleClient(tester);
        expect(_feed.listRequests.length, greaterThan(before));
        expect(find.text(l10n.feedModeBannerTitle), findsNothing);
        expect(find.byType(KezinEventCard), findsNWidgets(2));
        if (viewer.isSignedIn) {
          expect(sl<FakeFeedModeRemoteDataSource>().mode, 'personalized');
        }
      });

      testWidgets('turning it off with the switch reloads the feed; the '
          'switch stays only for a guest', (tester) async {
        await start(tester);
        final before = _feed.listRequests.length;
        await tester.tap(find.byType(KezinSwitch));
        await settleClient(tester);
        expect(_feed.listRequests.length, greaterThan(before));
        if (viewer.isSignedIn) {
          await _toEnd(tester);
          expect(_switchRow(), findsNothing);
        } else {
          await _toSwitch(tester);
          expect(_on(tester), isFalse);
        }
      });
    });
  }

  group('as a guest', () {
    testWidgets('turning it on from the feed saves it, reloads by time and '
        'says so in a snackbar (S2 step 1)', (tester) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      _feed.seed(_events());
      await pumpFeed(tester, size: const Size(360, 1600));
      await _toSwitch(tester);
      final l10n = await feedL10n(const Locale('en'));
      final before = _feed.listRequests.length;
      await tester.tap(find.byType(KezinSwitch));
      await settleClient(tester);
      expect(_feed.listRequests.length, greaterThan(before));
      expect(find.text(l10n.feedModeEnabled), findsOneWidget);
      expect(_on(tester), isTrue);
      expect(_feed.listRequests.last.mode, 'non_personalized');
    });
  });

  group('a signed-in user saves the mode on the server', () {
    Future<void> start(WidgetTester tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      _feed.seed(_events());
      await _storeNonPersonalized(_member);
      await pumpFeed(tester, size: const Size(360, 1600));
      await _toSwitch(tester);
    }

    for (final failure in [false, true]) {
      testWidgets(
        'loading shows on the switch row alone, the size unchanged, '
        '${failure ? 'failure' : 'success'}',
        (tester) async {
          await start(tester);
          await expectActionLoadsOnItsButton(
            tester,
            button: _switchRow(),
            operation: FakeFeedModeRemoteDataSource.writeOp,
            failWith: failure
                ? (statusCode: 500, errorCode: 'INTERNAL_ERROR')
                : null,
          );
        },
      );
    }

    /// The loading rule but for the size: what the feed itself owns.
    Future<void> tapAndHold(WidgetTester tester) async {
      FakeCallControl.instance.hold(FakeFeedModeRemoteDataSource.writeOp);
      await tester.tap(_switchRow());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('the switch row alone loads: one request, no second one, no '
        'other progress; success reloads', (tester) async {
      await start(tester);
      final calls = FakeCallControl.instance;
      final progressBefore = findProgressWidgets().evaluate().length;
      final before = _feed.listRequests.length;
      await tapAndHold(tester);
      expect(calls.calls(FakeFeedModeRemoteDataSource.writeOp), 1);
      expect(isLoadingAction(tester.widget(_switchRow())), isTrue);
      expect(findLoadingActions(), findsOneWidget);
      expect(
        find.descendant(
          of: _switchRow(),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
        reason: 'the spinner takes the place of the switch',
      );
      expect(
        findProgressWidgets().evaluate().length -
            find
                .descendant(of: _switchRow(), matching: findProgressWidgets())
                .evaluate()
                .length,
        progressBefore,
        reason: 'no progress widget outside the row',
      );
      await tester.tap(_switchRow(), warnIfMissed: false);
      await tester.pump();
      expect(calls.calls(FakeFeedModeRemoteDataSource.writeOp), 1);
      calls.release(FakeFeedModeRemoteDataSource.writeOp);
      await settleClient(tester);
      expect(findLoadingActions(), findsNothing);
      expect(sl<FakeFeedModeRemoteDataSource>().mode, 'personalized');
      expect(_feed.listRequests.length, greaterThan(before));
    });

    testWidgets('a failed save goes back with a snackbar and no reload', (
      tester,
    ) async {
      await start(tester);
      final l10n = await feedL10n(const Locale('en'));
      final before = _feed.listRequests.length;
      FakeCallControl.instance.failNext(FakeFeedModeRemoteDataSource.writeOp);
      await tapAndHold(tester);
      FakeCallControl.instance.release(FakeFeedModeRemoteDataSource.writeOp);
      await settleClient(tester);
      expect(find.text(l10n.feedModeTitle), findsOneWidget);
      expect(_on(tester), isTrue, reason: 'the previous value is back');
      expect(isLoadingAction(tester.widget(_switchRow())), isFalse);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(_feed.listRequests.length, before, reason: 'no reload');
    });

    testWidgets('a mode turned on in Settings shows after a pull to refresh', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      _feed.seed(_events());
      await pumpFeed(tester, size: const Size(360, 1600));
      final l10n = await feedL10n(const Locale('en'));
      expect(find.text(l10n.feedModeBannerTitle), findsNothing);
      await _storeNonPersonalized(_member);

      final refreshed = tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await settleClient(tester);
      await refreshed;

      expect(find.text(l10n.feedModeBannerTitle), findsOneWidget);
      await _toSwitch(tester);
      expect(_on(tester), isTrue);
    });

    testWidgets('a failed read of the mode hides the switch and the '
        'feed still loads (D2)', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      _feed.seed(_events());
      await _storeNonPersonalized(_member);
      FakeCallControl.instance.failNext(FakeFeedModeRemoteDataSource.readOp);
      await pumpFeed(tester, size: const Size(360, 1600));
      expect(find.byType(KezinEventCard), findsNWidgets(2));
      await _toEnd(tester);
      expect(_switchRow(), findsNothing);
    });
  });

  group('layout', () {
    testClientLayouts('the feed with the switch on', (tester, layout) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      _feed.seed(_events());
      await _storeNonPersonalized(_guest);
      await layout.pump(tester, routes: feedTestRoutes, path: feedTestPath);
      await _toSwitch(tester);
      expect(_switchRow(), findsOneWidget);
    });
  });
}
