// The states of the My events lists (BRQ-08 A1, A2, A9, AC3, AC4; Q-SAVE):
// first load, empty (each list), error with Retry, offline (no cache, and
// the cached list under the banner), pull to refresh, a guest, and the
// layout on the narrow phone and at large text in en, ru and kk.
// Pagination: the module loads one page of 100 (spec 107.1 D2, deferred), so
// there is no pagination to test.
import 'package:client_plans/client_plans.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../support/my_events_host.dart';

const _member = ClientViewer.signedIn();
final _start = DateTime.utc(2030, 6, 12, 14);

Finder _stateViewButton() => find.descendant(
  of: find.byType(KezinStateView),
  matching: find.byType(KezinButton),
);

Future<void> _openTab(
  WidgetTester tester,
  ClientPlansLocalizations l10n,
  String label,
) async {
  await tester.tap(find.text(label));
  await settleClient(tester);
}

Future<void> _pull(WidgetTester tester, Finder scrollable) async {
  await tester.fling(scrollable, const Offset(0, 400), 1000);
  await settleClient(tester);
}

List<FakePlanItem> _items() => [
  FakePlanItem.of(
    eventId: 'a',
    title: 'Board games',
    startAt: _start,
    relation: FakePlanRelation.going,
    unread: 1,
  ),
];

void main() {
  late ClientPlansLocalizations l10n;

  setUp(() async {
    l10n = await plansL10n(const Locale('en'));
  });

  Future<ClientTestRouter> pumpSignedIn(WidgetTester tester) async {
    final env = await ClientFakeEnvironment.create(viewer: _member);
    addTearDown(env.dispose);
    return pumpMyEvents(tester);
  }

  group('first load', () {
    testWidgets('shows a spinner and no content until the list arrives', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakePlans.seed('upcoming', _items());
      FakeCallControl.instance.hold(FakePlansRemoteDataSource.listOp);
      await pumpMyEvents(tester);
      expect(find.byType(KezinProgress), findsOneWidget);
      expect(find.text('Board games'), findsNothing);
      expect(find.byType(KezinStateView), findsNothing);
      FakeCallControl.instance.release(FakePlansRemoteDataSource.listOp);
      await settleClient(tester);
      expect(find.text('Board games'), findsOneWidget);
      expect(find.byType(KezinProgress), findsNothing);
    });

    testWidgets('the saved tab shows a spinner while it loads', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.hold(FakeSavedEventsRemoteDataSource.listOp);
      await pumpMyEvents(tester);
      await _openTab(tester, l10n, l10n.planTabSaved);
      expect(find.byType(KezinProgress), findsOneWidget);
      FakeCallControl.instance.release(FakeSavedEventsRemoteDataSource.listOp);
    });
  });

  group('empty lists (A2, AC3)', () {
    testWidgets('upcoming offers "Find an event" and "Create an event"', (
      tester,
    ) async {
      final shell = await pumpSignedIn(tester);
      expect(find.text(l10n.planUpcomingEmptyTitle), findsOneWidget);
      expect(find.text(l10n.planUpcomingEmptyDescription), findsOneWidget);
      await tester.tap(find.text(l10n.planFindEvent));
      expect(findEventTaps, 1);
      await tester.tap(find.text(l10n.planCreateEvent));
      await tester.pump();
      expect(shell.pushedPaths, contains(ClientEventsPaths.createEvent()));
    });

    testWidgets('past offers "Find an event" and "Create an event"', (
      tester,
    ) async {
      await pumpSignedIn(tester);
      await _openTab(tester, l10n, l10n.planTabPast);
      expect(find.text(l10n.planPastEmptyTitle), findsOneWidget);
      expect(find.text(l10n.planUpcomingEmptyTitle), findsNothing);
      expect(find.text(l10n.planFindEvent), findsOneWidget);
      expect(find.text(l10n.planCreateEvent), findsOneWidget);
    });

    testWidgets('saved explains how to save and offers "Find an event"', (
      tester,
    ) async {
      await pumpSignedIn(tester);
      await _openTab(tester, l10n, l10n.planTabSaved);
      expect(find.text(l10n.planSavedEmptyTitle), findsOneWidget);
      expect(find.text(l10n.planSavedEmptyDescription), findsOneWidget);
      expect(find.text(l10n.planFindEvent), findsOneWidget);
      expect(find.text(l10n.planCreateEvent), findsNothing);
      await tester.tap(find.text(l10n.planFindEvent));
      expect(findEventTaps, 1);
    });
  });

  group('error with Retry', () {
    testWidgets('a server error shows the error state and no items', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakePlans.seed('upcoming', _items());
      FakeCallControl.instance.failNext(
        FakePlansRemoteDataSource.listOp,
      );
      await pumpMyEvents(tester);
      expect(find.text(l10n.planLoadErrorTitle), findsOneWidget);
      expect(find.text(l10n.planLoadErrorDescription), findsOneWidget);
      expect(find.text('Board games'), findsNothing);
    });

    testWidgets('Retry loads on its own button and the list comes (success)', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakePlans.seed('upcoming', _items());
      FakeCallControl.instance.failNext(FakePlansRemoteDataSource.listOp);
      await pumpMyEvents(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _stateViewButton(),
        operation: FakePlansRemoteDataSource.listOp,
      );
      expect(find.text('Board games'), findsOneWidget);
    });

    testWidgets('Retry that fails again returns to normal', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.failNext(FakePlansRemoteDataSource.listOp);
      await pumpMyEvents(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _stateViewButton(),
        operation: FakePlansRemoteDataSource.listOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(l10n.planLoadErrorTitle), findsOneWidget);
    });

    testWidgets('the saved tab: Retry loads on its own button (success)', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakeSaved.seed([
        FakeSavedEvent(eventId: 's', title: 'Photo walk', startAt: _start),
      ]);
      FakeCallControl.instance.failNext(FakeSavedEventsRemoteDataSource.listOp);
      await pumpMyEvents(tester);
      await _openTab(tester, l10n, l10n.planTabSaved);
      await expectActionLoadsOnItsButton(
        tester,
        button: _stateViewButton(),
        operation: FakeSavedEventsRemoteDataSource.listOp,
      );
      expect(find.text('Photo walk'), findsOneWidget);
    });

    testWidgets('the saved tab: Retry that fails again returns to normal', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.failNext(FakeSavedEventsRemoteDataSource.listOp);
      await pumpMyEvents(tester);
      await _openTab(tester, l10n, l10n.planTabSaved);
      await expectActionLoadsOnItsButton(
        tester,
        button: _stateViewButton(),
        operation: FakeSavedEventsRemoteDataSource.listOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(l10n.planLoadErrorTitle), findsOneWidget);
    });
  });

  group('offline (A9)', () {
    testWidgets('no cache: the offline state, no banner, no items', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakePlans.seed('upcoming', _items());
      FakeCallControl.instance.failNextOffline(
        FakePlansRemoteDataSource.listOp,
      );
      await pumpMyEvents(tester);
      expect(find.text(l10n.planOfflineDescription), findsOneWidget);
      expect(find.byType(KezinBanner), findsNothing);
      expect(find.text('Board games'), findsNothing);
    });

    testWidgets('a failed pull to refresh keeps the last list under the '
        'offline banner; Retry loads on the banner and clears it', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakePlans.seed('upcoming', _items());
      await pumpMyEvents(tester);
      expect(find.byType(KezinBanner), findsNothing);
      FakeCallControl.instance.failNextOffline(
        FakePlansRemoteDataSource.listOp,
      );
      await _pull(tester, find.byType(Scrollable).first);
      expect(find.text(l10n.planOfflineBanner), findsOneWidget);
      expect(find.text('Board games'), findsOneWidget);
      // The unread count is the last known one.
      expect(
        find.byWidgetPredicate(
          (w) => w is KezinButton && w.label == l10n.planChatEntryUnread('1'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text(l10n.planRetry));
      await settleClient(tester);
      expect(find.byType(KezinBanner), findsNothing);
      expect(find.text('Board games'), findsOneWidget);
    });
  });

  group('pull to refresh', () {
    testWidgets('reloads the list and shows what the server holds now', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakePlans.seed('upcoming', _items());
      await pumpMyEvents(tester);
      final before = FakeCallControl.instance.calls(
        FakePlansRemoteDataSource.listOp,
      );
      fakePlans.seed('upcoming', [
        ..._items(),
        FakePlanItem.of(
          eventId: 'b',
          title: 'Run club',
          startAt: _start.add(const Duration(days: 1)),
          relation: FakePlanRelation.pending,
        ),
      ]);
      await _pull(tester, find.byType(Scrollable).first);
      expect(
        FakeCallControl.instance.calls(FakePlansRemoteDataSource.listOp),
        before + 1,
      );
      expect(find.text('Run club'), findsOneWidget);
    });

    testWidgets('an empty list can be pulled too', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      await pumpMyEvents(tester);
      fakePlans.seed('upcoming', _items());
      await _pull(tester, find.byType(Scrollable).first);
      expect(find.text('Board games'), findsOneWidget);
    });
  });

  group('a guest (BRQ-08 A1, AC4)', () {
    testWidgets('the module view shows no events and no items for a viewer '
        'the server does not know', (tester) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      fakePlans.seed('upcoming', _items());
      fakeSaved.seed([
        FakeSavedEvent(eventId: 's', title: 'Photo walk', startAt: _start),
      ]);
      await pumpMyEvents(tester);
      expect(find.text('Board games'), findsNothing);
      await _openTab(tester, l10n, l10n.planTabSaved);
      expect(find.text('Photo walk'), findsNothing);
    });
  });

  group('layout', () {
    testClientLayouts('upcoming and past with long texts', (
      tester,
      layout,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      const longTitle =
          'Вечер настольных игр и знакомств для всех, кто любит Алматы '
          'и хорошую компанию в кофейне на проспекте Абая';
      fakePlans
        ..seed('upcoming', [
          for (final relation in FakePlanRelation.values)
            FakePlanItem.of(
              eventId: relation.name,
              title: longTitle,
              startAt: _start,
              relation: relation,
              unread: 120,
              waitlistPosition: 12,
            ),
          FakePlanItem.of(
            eventId: 'cancelled',
            title: longTitle,
            startAt: _start,
            relation: FakePlanRelation.going,
            state: 'cancelled',
            cancellationReason:
                'Организатор заболел и не сможет провести встречу в этот день',
          ),
        ])
        ..seed('past', [
          FakePlanItem.of(
            eventId: 'author',
            title: longTitle,
            startAt: _start,
            relation: FakePlanRelation.organizer,
            state: 'completed',
            organizerCheckOff: 'not_recorded',
            chatReadOnly: true,
          ),
          FakePlanItem.of(
            eventId: 'missed',
            title: longTitle,
            startAt: _start,
            relation: FakePlanRelation.going,
            state: 'completed',
            participationStatus: 'unrecorded',
          ),
        ]);
      await layout.pump(
        tester,
        routes: [myEventsHostRoute],
        path: myEventsHostPath,
      );
      expect(find.byType(KezinEventCard), findsWidgets);
      final l10n = await plansL10n(layout.locale);
      await tester.tap(find.text(l10n.planTabPast));
      await settleClient(tester);
      expect(find.byType(KezinEventCard), findsWidgets);
    });

    testClientLayouts('saved with long texts', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakeSaved.seed([
        FakeSavedEvent(
          eventId: 's',
          title:
              'Фотопрогулка по старому городу с остановкой на кофе и '
              'разговорами о путешествиях',
          startAt: _start,
          locationLabel: 'Парк имени Первого Президента, главный вход',
        ),
      ]);
      await layout.pump(
        tester,
        routes: [myEventsHostRoute],
        path: myEventsHostPath,
      );
      final l10n = await plansL10n(layout.locale);
      // With enlarged text the tab row scrolls instead of cutting labels.
      await tester.ensureVisible(find.text(l10n.planTabSaved));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.planTabSaved));
      await settleClient(tester);
      expect(find.byType(KezinEventCard), findsOneWidget);
    });
  });
}
