// The Saved tab of My events (Q-SAVE, spec 107.3): what a saved event shows
// for each event state, and the unsave / undo actions on the real bloc, use
// cases and repository with the server faked. Statuses come from the spec:
// «Cancelled» (cancelled), «Unavailable» (hidden), «Ended» (completed or past
// its end), otherwise «You are going», «No seats» or the seats left.
import 'package:client_plans/client_plans.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../support/my_events_host.dart';

const _member = ClientViewer.signedIn();
final _start = DateTime.utc(2030, 6, 12, 14);

enum _State { open, going, full, cancelled, hidden, completed, pastEnd }

enum _Label { seats, going, noSeats, cancelled, unavailable, ended }

FakeSavedEvent _seed(_State state) => switch (state) {
  _State.open => FakeSavedEvent(
    eventId: 'e',
    title: state.name,
    startAt: _start,
  ),
  _State.going => FakeSavedEvent(
    eventId: 'e',
    title: state.name,
    startAt: _start,
    going: true,
  ),
  _State.full => FakeSavedEvent(
    eventId: 'e',
    title: state.name,
    startAt: _start,
    joinedCount: 10,
  ),
  _State.cancelled => FakeSavedEvent(
    eventId: 'e',
    title: state.name,
    startAt: _start,
    state: 'cancelled',
  ),
  _State.hidden => FakeSavedEvent(
    eventId: 'e',
    title: state.name,
    startAt: _start,
    state: 'hidden',
  ),
  _State.completed => FakeSavedEvent(
    eventId: 'e',
    title: state.name,
    startAt: _start,
    state: 'completed',
  ),
  _State.pastEnd => FakeSavedEvent(
    eventId: 'e',
    title: state.name,
    startAt: DateTime.utc(2020, 1, 1, 14),
  ),
};

const _expected = {
  _State.open: _Label.seats,
  _State.going: _Label.going,
  _State.full: _Label.noSeats,
  _State.cancelled: _Label.cancelled,
  _State.hidden: _Label.unavailable,
  _State.completed: _Label.ended,
  _State.pastEnd: _Label.ended,
};

String _text(ClientPlansLocalizations l10n, _Label label) => switch (label) {
  _Label.seats => l10n.planSavedSeatsLeft(6),
  _Label.going => l10n.planStatusGoing,
  _Label.noSeats => l10n.planSavedFull,
  _Label.cancelled => l10n.planStatusCancelled,
  _Label.unavailable => l10n.planSavedHidden,
  _Label.ended => l10n.planSavedEnded,
};

List<ShownWhen<_State>> _matrix(ClientPlansLocalizations l10n) => [
  for (final label in _Label.values)
    ShownWhen(
      'the "${label.name}" status',
      brq: 'Q-SAVE, spec 107.3 (stub statuses)',
      when: {
        for (final entry in _expected.entries)
          if (entry.value == label) entry.key,
      },
      finder: () => find.text(_text(l10n, label)),
    ),
  ShownWhen(
    'the Save toggle (on)',
    brq: 'Q-SAVE (every saved event can be dropped, also a cancelled one)',
    when: {..._State.values},
    finder: () => find.byType(KezinToggleIconButton),
  ),
];

Future<void> _openSaved(WidgetTester tester, Locale locale) async {
  final l10n = await plansL10n(locale);
  await tester.tap(find.text(l10n.planTabSaved));
  await settleClient(tester);
}

void main() {
  group('statuses', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final state in _State.values) {
        testWidgets('${state.name} in ${locale.languageCode}', (tester) async {
          final env = await ClientFakeEnvironment.create(viewer: _member);
          addTearDown(env.dispose);
          fakeSaved.seed([_seed(state)]);
          await pumpMyEvents(tester, locale: locale);
          await _openSaved(tester, locale);
          expect(find.text(state.name), findsOneWidget);
          expectShownWhen(_matrix(await plansL10n(locale)), state);
        });
      }
    }
  });

  group('unsave and undo', () {
    late ClientPlansLocalizations l10n;

    setUp(() async {
      l10n = await plansL10n(const Locale('en'));
    });

    Future<void> pumpTwoSaved(WidgetTester tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakeSaved.seed([
        FakeSavedEvent(eventId: 'a', title: 'First', startAt: _start),
        FakeSavedEvent(eventId: 'b', title: 'Second', startAt: _start),
      ]);
      await pumpMyEvents(tester);
      await _openSaved(tester, const Locale('en'));
    }

    Finder toggleOf(String title) => find.descendant(
      of: find.ancestor(
        of: find.text(title),
        matching: find.byType(KezinEventCard),
      ),
      matching: find.byType(KezinToggleIconButton),
    );

    testWidgets('unsave removes the card at once, sends one request and '
        'offers Undo in a snackbar', (tester) async {
      await pumpTwoSaved(tester);
      FakeCallControl.instance.hold(FakeSavedEventsRemoteDataSource.unsaveOp);
      await tester.tap(toggleOf('First'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('First'), findsNothing);
      expect(find.text('Second'), findsOneWidget);
      expect(find.text(l10n.planSavedRemoved), findsOneWidget);
      expect(find.text(l10n.planSavedUndo), findsOneWidget);
      // No separate progress for the action while it is in flight.
      expect(findProgressWidgets(), findsNothing);
      expect(
        FakeCallControl.instance.calls(
          FakeSavedEventsRemoteDataSource.unsaveOp,
        ),
        1,
      );
      FakeCallControl.instance.release(
        FakeSavedEventsRemoteDataSource.unsaveOp,
      );
      await settleClient(tester);
      expect(fakeSaved.savedIds, ['b']);
    });

    testWidgets('Undo puts the card back in its place and saves it again', (
      tester,
    ) async {
      await pumpTwoSaved(tester);
      await tester.tap(toggleOf('First'));
      await settleClient(tester);
      await tester.tap(find.text(l10n.planSavedUndo));
      await settleClient(tester);
      expect(find.text('First'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('First')).dy,
        lessThan(tester.getTopLeft(find.text('Second')).dy),
      );
      expect(fakeSaved.requests, [
        (eventId: 'a', saved: false),
        (eventId: 'a', saved: true),
      ]);
      expect(fakeSaved.savedIds, ['a', 'b']);
    });

    testWidgets('a failed unsave puts the card back and shows an error', (
      tester,
    ) async {
      await pumpTwoSaved(tester);
      FakeCallControl.instance.failNext(
        FakeSavedEventsRemoteDataSource.unsaveOp,
      );
      await tester.tap(toggleOf('First'));
      await settleClient(tester);
      expect(find.text('First'), findsOneWidget);
      expect(find.text(l10n.planSavedUpdateFailed), findsOneWidget);
      expect(fakeSaved.savedIds, ['a', 'b']);
    });

    testWidgets('an unsave while offline says so and restores the card', (
      tester,
    ) async {
      await pumpTwoSaved(tester);
      FakeCallControl.instance.failNextOffline(
        FakeSavedEventsRemoteDataSource.unsaveOp,
      );
      await tester.tap(toggleOf('First'));
      await settleClient(tester);
      expect(find.text('First'), findsOneWidget);
      expect(find.text(l10n.planOfflineDescription), findsOneWidget);
    });

    testWidgets('unsaving the last card shows the empty state', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakeSaved.seed([
        FakeSavedEvent(eventId: 'a', title: 'Only', startAt: _start),
      ]);
      await pumpMyEvents(tester);
      await _openSaved(tester, const Locale('en'));
      await tester.tap(toggleOf('Only'));
      await settleClient(tester);
      expect(find.text(l10n.planSavedEmptyTitle), findsOneWidget);
    });

    testWidgets('a card opens its event page', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakeSaved.seed([
        FakeSavedEvent(eventId: 'a', title: 'First', startAt: _start),
      ]);
      final shell = await pumpMyEvents(tester);
      await _openSaved(tester, const Locale('en'));
      await tester.tap(find.text('First'));
      await tester.pump();
      expect(shell.pushedPaths, contains(ClientEventsPaths.eventPageOf('a')));
    });
  });

  test(
    'unsave shows the loading state of its button',
    () {},
    skip:
        'The Save toggle of KezinEventCard (KezinToggleIconButton) has no '
        'loading state, and the tab unsaves optimistically with Undo (spec '
        '107.3): needs modules/shared KezinEventCard / design_system change '
        'if the founder wants the loading-button rule here',
  );
}
