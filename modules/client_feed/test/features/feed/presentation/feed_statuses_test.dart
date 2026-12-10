// What a feed card shows per event status, fullness and viewer state
// (BRQ-03 S1.4, A1, R1, R2, R5, R9, AC2, AC4, AC7), in en and ru, and the
// time groups of the list (S1.2).
import 'package:client_feed/client_feed.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/feed_ui_harness.dart';

/// One card state of the matrix and what its stub label says for a guest
/// and for a signed-in viewer.
typedef _Case = ({
  String name,
  FakeFeedEvent event,
  String Function(ClientFeedLocalizations l10n) signedInLabel,
  String Function(ClientFeedLocalizations l10n) guestLabel,
});

FakeFeedEvent _event({
  String? viewerParticipation,
  int? waitlistPosition,
  int capacity = 10,
  int joined = 2,
  bool isFull = false,
}) => FakeFeedEvent(
  id: 'e1',
  title: 'Evening run',
  startAt: feedStart(),
  capacity: capacity,
  joinedCount: joined,
  isFull: isFull,
  viewerParticipation: viewerParticipation,
  viewerWaitlistPosition: waitlistPosition,
);

final List<_Case> _cases = [
  (
    name: 'seats left',
    event: _event(),
    signedInLabel: (l10n) => l10n.feedCardSeatsLeft(7),
    guestLabel: (l10n) => l10n.feedCardSeatsLeft(7),
  ),
  (
    name: 'the last seat',
    event: _event(joined: 8),
    signedInLabel: (l10n) => l10n.feedCardSeatsLeft(1),
    guestLabel: (l10n) => l10n.feedCardSeatsLeft(1),
  ),
  (
    name: 'full (BRQ-03 A1)',
    event: _event(isFull: true, joined: 9),
    signedInLabel: (l10n) => l10n.feedCardWaitlist,
    guestLabel: (l10n) => l10n.feedCardWaitlist,
  ),
  (
    name: 'no seats left but not flagged full',
    event: _event(joined: 9),
    signedInLabel: (l10n) => l10n.feedCardWaitlist,
    guestLabel: (l10n) => l10n.feedCardWaitlist,
  ),
  (
    name: 'the viewer goes',
    event: _event(viewerParticipation: 'going'),
    signedInLabel: (l10n) => l10n.feedCardGoing,
    guestLabel: (l10n) => l10n.feedCardSeatsLeft(7),
  ),
  (
    name: 'the viewer requested',
    event: _event(viewerParticipation: 'pending'),
    signedInLabel: (l10n) => l10n.feedCardRequested,
    guestLabel: (l10n) => l10n.feedCardSeatsLeft(7),
  ),
  (
    name: 'the viewer is on the waitlist',
    event: _event(isFull: true, joined: 9, waitlistPosition: 3),
    signedInLabel: (l10n) => l10n.feedCardWaitlistPosition(3),
    guestLabel: (l10n) => l10n.feedCardWaitlist,
  ),
];

/// Every label a stub can show: exactly one is on a card.
List<String> _allLabels(ClientFeedLocalizations l10n) => [
  l10n.feedCardSeatsLeft(7),
  l10n.feedCardSeatsLeft(1),
  l10n.feedCardWaitlist,
  l10n.feedCardGoing,
  l10n.feedCardRequested,
  l10n.feedCardWaitlistPosition(3),
];

void main() {
  group('the status label of a card', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final viewer in [
        ClientViewer.guest,
        const ClientViewer.signedIn(),
      ]) {
        for (final c in _cases) {
          testWidgets(
            '${c.name}, ${viewer.label}, ${locale.languageCode}',
            (tester) async {
              final env = await ClientFakeEnvironment.create(viewer: viewer);
              addTearDown(env.dispose);
              sl<FakeFeedRemoteDataSource>().seed([c.event]);
              await pumpFeed(tester, locale: locale);
              final l10n = await feedL10n(locale);
              final expected = viewer.isSignedIn
                  ? c.signedInLabel(l10n)
                  : c.guestLabel(l10n);
              expect(find.text(expected), findsOneWidget);
              for (final other in _allLabels(
                l10n,
              ).where((l) => l != expected)) {
                expect(
                  find.text(other),
                  findsNothing,
                  reason: '"$other" is not this card\'s status',
                );
              }
            },
          );
        }
      }
    }
  });

  group('the parts of a card', () {
    testWidgets('participants count the organizer: (joined + 1) of capacity', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      sl<FakeFeedRemoteDataSource>().seed([_event()]);
      await pumpFeed(tester);
      final l10n = await feedL10n(const Locale('en'));
      expect(find.text(l10n.feedCardParticipants(3, 10)), findsOneWidget);
    });

    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets(
        'category, restriction, place, organizer in ${locale.languageCode}',
        (
          tester,
        ) async {
          final env = await ClientFakeEnvironment.create();
          addTearDown(env.dispose);
          sl<FakeFeedRemoteDataSource>().seed([
            FakeFeedEvent(
              id: 'e1',
              title: 'Evening run',
              startAt: feedStart(),
              restrictionLabel: 'Women only',
              districtName: 'Medeu',
              locationLabel: 'Medeu rink',
              organizerCommercial: true,
              organizerEventsCreated: 24,
              organizerAttendancePercent: 80,
            ),
          ]);
          await pumpFeed(tester, locale: locale);
          final l10n = await feedL10n(locale);
          expect(
            find.descendant(
              of: find.byType(KezinEventCard),
              matching: find.text('Sport'),
            ),
            findsOneWidget,
          );
          expect(
            find.text('Women only'),
            findsOneWidget,
            reason: 'BRQ-03 AC4, R5: the restriction is a label on the card',
          );
          expect(find.text('Almaty · Medeu · Medeu rink'), findsOneWidget);
          expect(find.text('Aigerim'), findsOneWidget);
          expect(
            find.text(
              l10n.feedCardOrganizerStats(24, l10n.feedCardAttendanceValue(80)),
            ),
            findsOneWidget,
          );
          expect(find.text(l10n.feedCardCommercial), findsOneWidget);
        },
      );
    }

    testWidgets('no recorded events: the attendance is the dash, no badge', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      sl<FakeFeedRemoteDataSource>().seed([_event()]);
      await pumpFeed(tester);
      final l10n = await feedL10n(const Locale('en'));
      expect(
        find.text(l10n.feedCardOrganizerStats(5, l10n.feedCardAttendanceNone)),
        findsOneWidget,
        reason: 'BRQ-03 S1.4, BRQ-02 R3',
      );
      expect(find.text(l10n.feedCardCommercial), findsNothing);
    });

    testWidgets('a card without a restriction shows no restriction label', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      sl<FakeFeedRemoteDataSource>().seed([_event()]);
      await pumpFeed(tester);
      expect(find.text('Women only'), findsNothing);
    });
  });

  group('events the feed never shows (BRQ-03 R1, R2, AC2, AC7)', () {
    testWidgets('cancelled, hidden, draft and private events are absent', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      final start = feedStart();
      sl<FakeFeedRemoteDataSource>().seed([
        FakeFeedEvent(id: 'ok', title: 'Visible', startAt: start),
        FakeFeedEvent(
          id: 'c',
          title: 'Cancelled one',
          startAt: start,
          state: 'cancelled',
        ),
        FakeFeedEvent(
          id: 'h',
          title: 'Hidden one',
          startAt: start,
          state: 'hidden',
        ),
        FakeFeedEvent(
          id: 'd',
          title: 'Draft one',
          startAt: start,
          state: 'draft',
        ),
        FakeFeedEvent(
          id: 'p',
          title: 'Private one',
          startAt: start,
          isPublic: false,
        ),
      ]);
      await pumpFeed(tester);
      expect(find.text('Visible'), findsOneWidget);
      for (final title in [
        'Cancelled one',
        'Hidden one',
        'Draft one',
        'Private one',
      ]) {
        expect(find.text(title), findsNothing, reason: title);
      }
    });
  });

  group('time groups (BRQ-03 S1.2)', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets('a header on the first card of each group, in order, '
          '${locale.languageCode}', (tester) async {
        final env = await ClientFakeEnvironment.create();
        addTearDown(env.dispose);
        sl<FakeFeedRemoteDataSource>().seed([
          FakeFeedEvent(
            id: 'a',
            title: 'Alpha',
            startAt: feedStart(days: 0),
            timeGroup: 'today',
          ),
          FakeFeedEvent(
            id: 'b',
            title: 'Bravo',
            startAt: feedStart(days: 1),
            timeGroup: 'tomorrow',
          ),
          FakeFeedEvent(
            id: 'c',
            title: 'Charlie',
            startAt: feedStart(days: 2),
            timeGroup: 'this_weekend',
          ),
          FakeFeedEvent(
            id: 'd',
            title: 'Delta',
            startAt: feedStart(),
          ),
          FakeFeedEvent(
            id: 'e',
            title: 'Echo',
            startAt: feedStart(days: 4),
          ),
          FakeFeedEvent(
            id: 'f',
            title: 'Foxtrot',
            startAt: feedStart(days: 5),
            timeGroup: 'unknown_group',
          ),
        ]);
        await pumpFeed(tester, locale: locale, size: const Size(360, 3000));
        final l10n = await feedL10n(locale);
        final headers = [
          l10n.feedTimeGroupToday,
          l10n.feedTimeGroupTomorrow,
          l10n.feedTimeGroupThisWeekend,
          l10n.feedTimeGroupLater,
        ];
        for (final header in headers) {
          expect(
            find.text(header),
            findsOneWidget,
            reason: 'one header per group (an unknown group reads as Later)',
          );
        }
        final ys = [
          for (final header in headers) tester.getTopLeft(find.text(header)).dy,
        ];
        expect(ys, [...ys]..sort(), reason: 'the groups keep their order');
        expect(
          tester.getTopLeft(find.text('Alpha')).dy,
          greaterThan(ys[0]),
          reason: 'a header sits above the first card of its group',
        );
        expect(find.byType(KezinEventCard), findsNWidgets(6));
      });
    }
  });
}
