// Who sees what on the feed (BRQ-03 S1, 4.2, R7, R9, AC10; BRQ-01 S1, S2,
// R1, A5): a guest and a signed-in user on the real FeedView, real blocs,
// use cases and repositories, over the fake server.
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/feed_ui_harness.dart';

const _guest = ClientViewer.guest;
const _member = ClientViewer.signedIn();
const _unverifiedPhone = ClientViewer.signedIn(phoneVerified: false);
const _noRiskAcknowledgment = ClientViewer.signedIn(
  participantRiskAcknowledged: false,
);

final _viewers = [_guest, _member, _unverifiedPhone, _noRiskAcknowledgment];
final _signedIn = {_member, _unverifiedPhone, _noRiskAcknowledgment};

/// The events of the matrix: one the viewer goes to, one with free seats.
List<FakeFeedEvent> _events() => [
  FakeFeedEvent(
    id: 'going',
    title: 'Evening run',
    startAt: feedStart(),
    viewerParticipation: 'going',
  ),
  FakeFeedEvent(
    id: 'open',
    title: 'Board games',
    startAt: feedStart(days: 4),
    organizerName: 'Dana',
  ),
];

Finder _card(String title) => find.ancestor(
  of: find.text(title),
  matching: find.byType(KezinEventCard),
);

Finder _saveOf(String title) => find.descendant(
  of: _card(title),
  matching: find.byType(KezinToggleIconButton),
);

void main() {
  Future<ClientTestRouter> pump(
    WidgetTester tester,
    ClientViewer viewer, {
    Locale locale = const Locale('en'),
    List<FakeFeedEvent>? events,
  }) async {
    final env = await ClientFakeEnvironment.create(viewer: viewer);
    addTearDown(env.dispose);
    sl<FakeFeedRemoteDataSource>().seed(events ?? _events());
    final shell = await pumpFeed(
      tester,
      locale: locale,
      size: const Size(360, 2400),
    );
    // The fake feed answers without a request that no fake answered.
    expect(env.apiRequestsWithoutFake, isEmpty);
    return shell;
  }

  group('who sees what', () {
    final matrix = <ShownWhen<ClientViewer>>[
      ShownWhen(
        'the cards of Published Public Events',
        brq: 'BRQ-03 4.2 (a guest uses the feed), S1',
        when: _viewers.toSet(),
        finder: () => find.byType(KezinEventCard),
      ),
      ShownWhen(
        'the organizer name and public stats on a card',
        brq: 'BRQ-03 4.2, S1.4; BRQ-01 R1',
        when: _viewers.toSet(),
        finder: () => find.text('Aigerim'),
      ),
      ShownWhen(
        'the Save toggle of a card',
        brq: 'BRQ-03 S1.4, A5 (a guest taps it, the wall opens)',
        when: _viewers.toSet(),
        finder: () => find.byType(KezinToggleIconButton),
      ),
      ShownWhen(
        'the search bar and the filter button',
        brq: 'BRQ-03 4.2 (a guest uses filters and search), S3, S4',
        when: _viewers.toSet(),
        finder: () => find.byType(KezinSearchBar),
      ),
      ShownWhen(
        'the viewer status "going" on a card',
        brq: 'BRQ-03 S1.4 (what the viewer is); a guest has no viewer state',
        when: _signedIn,
        finder: () => find.text("You're going"),
      ),
    ];

    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final viewer in _viewers) {
        testWidgets('${viewer.label} in ${locale.languageCode}', (
          tester,
        ) async {
          await pump(tester, viewer, locale: locale);
          final l10n = await feedL10n(locale);
          if (locale.languageCode == 'en') {
            expectShownWhen(matrix, viewer);
          } else {
            // Same matrix, the texts looked up for the locale.
            expect(find.byType(KezinEventCard), findsNWidgets(2));
            expect(find.text('Aigerim'), findsOneWidget);
            expect(find.byType(KezinToggleIconButton), findsNWidgets(2));
            expect(
              find.text(l10n.feedCardGoing),
              viewer.isSignedIn ? findsOneWidget : findsNothing,
            );
          }
        });
      }
    }

    testWidgets('no text says verified, safe or checked (BRQ-03 R9)', (
      tester,
    ) async {
      for (final locale in clientTestLocales) {
        await pump(
          tester,
          _member,
          locale: locale,
          events: [
            FakeFeedEvent(
              id: 'e1',
              title: 'Evening run',
              startAt: feedStart(),
              organizerCommercial: true,
              organizerAttendancePercent: 90,
              restrictionLabel: '18-35',
              viewerParticipation: 'going',
            ),
          ],
        );
        final banned = RegExp(
          r'verified|\bsafe\b|checked|провер|безопас|тексер',
          caseSensitive: false,
        );
        final texts = [
          for (final text in tester.widgetList<Text>(find.byType(Text)))
            ?text.data,
        ];
        expect(
          texts.where(banned.hasMatch),
          isEmpty,
          reason: 'UI texts in ${locale.languageCode}',
        );
      }
    });
  });

  group('what the request carries', () {
    testWidgets('a guest sends the device city and interests', (tester) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      await sl<GuestChoicesStore>().finish(
        const GuestChoices(
          cityId: 'city-almaty',
          interestIds: ['cat-music', 'cat-sport'],
        ),
      );
      sl<FakeFeedRemoteDataSource>().seed(_events());
      await pumpFeed(tester, size: const Size(360, 2400));
      final request = sl<FakeFeedRemoteDataSource>().listRequests.first;
      expect(request.cityId, 'city-almaty');
      expect(request.rankingInterestIds, ['cat-music', 'cat-sport']);
      expect(request.mode, 'personalized');
    });

    testWidgets('a signed-in user sends neither city nor interests', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      await sl<GuestChoicesStore>().finish(
        const GuestChoices(cityId: 'city-almaty', interestIds: ['cat-music']),
      );
      sl<FakeFeedRemoteDataSource>().seed(_events());
      await pumpFeed(tester, size: const Size(360, 2400));
      final request = sl<FakeFeedRemoteDataSource>().listRequests.first;
      expect(request.cityId, isNull);
      expect(request.rankingInterestIds, isEmpty);
      expect(request.mode, isNull);
    });
  });

  group('ranking by interests', () {
    final events = [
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

    testWidgets('a guest with the interest sees it first (AC1)', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      await sl<GuestChoicesStore>().finish(
        const GuestChoices(cityId: 'city-almaty', interestIds: ['cat-sport']),
      );
      sl<FakeFeedRemoteDataSource>().seed(events);
      await pumpFeed(tester, size: const Size(360, 2400));
      expect(
        tester.getTopLeft(find.text('Morning run')).dy,
        lessThan(tester.getTopLeft(find.text('Music night')).dy),
        reason: 'BRQ-03 AC1: the interest ranks above the earlier event',
      );
    });

    testWidgets('a signed-in user with the interest sees it first (AC1)', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      sl<FakeFeedRemoteDataSource>()
        ..userInterestIds = ['cat-sport']
        ..seed(events);
      await pumpFeed(tester, size: const Size(360, 2400));
      expect(
        tester.getTopLeft(find.text('Morning run')).dy,
        lessThan(tester.getTopLeft(find.text('Music night')).dy),
      );
    });
  });

  group('taps', () {
    testWidgets('a card opens its event page', (tester) async {
      final shell = await pump(tester, _guest);
      await tester.tap(
        find.descendant(
          of: find.byType(KezinEventCard),
          matching: find.text('Board games'),
        ),
      );
      await tester.pump();
      expect(shell.pushedPaths, [ClientEventsPaths.eventPageOf('open')]);
    });

    for (final viewer in [_guest, _member]) {
      testWidgets(
        '${viewer.label} tapping an organizer asks the shell for the profile '
        'path and no profile request is made (AC10)',
        (tester) async {
          final env = await ClientFakeEnvironment.create(viewer: viewer);
          addTearDown(env.dispose);
          sl<FakeFeedRemoteDataSource>().seed(_events());
          final shell = await pumpFeed(tester, size: const Size(360, 2400));
          await tester.tap(find.text('Dana'));
          await tester.pump();
          // The app router guard turns this path into the registration wall
          // for a guest (tested in apps/client_app); the feed only asks.
          expect(shell.pushedPaths, [
            ClientProfilePaths.publicProfileOf('organizer-1'),
          ]);
          expect(env.apiRequestsWithoutFake, isEmpty);
        },
      );
    }
  });

  group('Save on a card', () {
    testWidgets('a guest meets the wall with the save action, no request', (
      tester,
    ) async {
      final shell = await pump(tester, _guest);
      await tester.tap(_saveOf('Board games'));
      await tester.pump();
      expect(shell.authWallRequested, isTrue, reason: 'BRQ-03 A5');
      final intent = shell.pendingIntents.single as PendingAction;
      expect(intent.type, PendingAction.saveEventType);
      expect(intent.eventId, 'open');
      expect(sl<FakeEventSaver>().requests, isEmpty);
      expect(
        FakeCallControl.instance.calls(FakeEventSaver.saveOp),
        0,
        reason: 'a guest sends no save request',
      );
    });

    testWidgets('a signed-in user saves the event: one request, it stays', (
      tester,
    ) async {
      final shell = await pump(tester, _member);
      await tester.tap(_saveOf('Board games'));
      await settleClient(tester);
      expect(sl<FakeEventSaver>().requests, [(eventId: 'open', saved: true)]);
      expect(shell.authWallRequested, isFalse);
      expect(
        tester.widget<KezinToggleIconButton>(_saveOf('Board games')).selected,
        isTrue,
      );
    });

    testWidgets('a saved event shows saved after a reload', (tester) async {
      await pump(
        tester,
        _member,
        events: [
          FakeFeedEvent(
            id: 'kept',
            title: 'Kept',
            startAt: feedStart(),
            viewerSaved: true,
          ),
        ],
      );
      expect(
        tester.widget<KezinToggleIconButton>(_saveOf('Kept')).selected,
        isTrue,
      );
    });

    testWidgets('a second tap while the save runs sends no second request', (
      tester,
    ) async {
      await pump(tester, _member);
      FakeCallControl.instance.hold(FakeEventSaver.saveOp);
      await tester.tap(_saveOf('Board games'));
      await tester.pump();
      await tester.tap(_saveOf('Board games'), warnIfMissed: false);
      await tester.pump();
      expect(FakeCallControl.instance.calls(FakeEventSaver.saveOp), 1);
      expect(
        findLoadingActions(),
        findsNothing,
        reason:
            'the toggle has no loading state: it flips at once and reverts '
            'on failure (no spinner elsewhere either)',
      );
      FakeCallControl.instance.release(FakeEventSaver.saveOp);
      await settleClient(tester);
    });

    testWidgets('a failed save goes back and says so with a snackbar', (
      tester,
    ) async {
      await pump(tester, _member);
      final l10n = await feedL10n(const Locale('en'));
      FakeCallControl.instance.failNext(FakeEventSaver.saveOp);
      await tester.tap(_saveOf('Board games'));
      await settleClient(tester);
      expect(
        tester.widget<KezinToggleIconButton>(_saveOf('Board games')).selected,
        isFalse,
      );
      expect(find.text(l10n.feedSaveFailedAdd), findsOneWidget);
    });
  });
}
