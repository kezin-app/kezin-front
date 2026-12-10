// The cancellation dialog (BRQ-04 S3, R9, A6, A10, AC7, AC8; spec 105-6): who
// can cancel what, what each event status allows, the reason rules, and the
// loading state of the submit button.
import 'dart:async';

import 'package:client_events/client_events.dart';
import 'package:client_events/src/features/event_editor/presentation/screens/event_cancel_screen.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SnackBar;

import 'event_editor_test_support.dart';

class _Opened {
  _Opened(this.shell, this.result);

  final ClientTestRouter shell;

  /// What the dialog closed with: `true` / `false` (counted in reputation),
  /// null (kept); `pending` until it closes.
  final Future<bool?> result;
}

FakeOrganizerEvent _event(
  FakeOrganizerEvents events, {
  String state = 'published',
  int joined = 2,
  DateTime? startAt,
}) {
  final event = events.seed(
    authorId: 'user-1',
    state: state,
    startAt: startAt ?? DateTime.now().toUtc().add(const Duration(days: 2)),
  );
  for (var i = 0; i < joined; i++) {
    event.roster.add(FakeOrganizerPerson(id: 'p-$i', name: 'Guest $i'));
  }
  return event;
}

Future<_Opened> _open(
  WidgetTester tester, {
  required ClientViewer viewer,
  void Function(FakeOrganizerEvents events)? seed,
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  seed?.call(serverEvents);
  final shell = await pumpClientRoutes(
    tester,
    routes: editorTestRoutes,
    path: '/base',
    locale: locale,
    size: size,
    textScale: textScale,
  );
  final result = shell.root.push<bool>(EventCancelRoute(eventId: 'e-1'));
  await settleClient(tester);
  return _Opened(shell, result);
}

Finder _submit(ClientEventsLocalizations l10n) =>
    find.widgetWithText(KezinButton, l10n.eventCancelSubmit);

Finder _keep(ClientEventsLocalizations l10n) =>
    find.widgetWithText(KezinButton, l10n.eventCancelKeep);

bool _enabled(WidgetTester tester, Finder button) =>
    tester.widget<KezinButton>(button).onPressed != null;

String _reasonLabel(ClientEventsLocalizations l10n, int index) => [
  l10n.eventCancelReasonWeather,
  l10n.eventCancelReasonNotEnough,
  l10n.eventCancelReasonCannotAttend,
  l10n.eventCancelReasonVenue,
  l10n.eventCancelReasonOther,
][index];

List<ShownWhen<bool>> _reasonMatrix(ClientEventsLocalizations l10n) => [
  ShownWhen(
    'the text field for "Other"',
    brq: 'BRQ-04 S3.1 (other, with text)',
    when: {true},
    finder: () => fieldLabelled(l10n.eventCancelTextLabel),
  ),
];

void main() {
  group('the dialog (BRQ-04 S3.1, AC7)', () {
    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      testWidgets('lists the five reasons and keeps submit disabled in '
          '${locale.languageCode}', (tester) async {
        await _open(
          tester,
          viewer: member,
          locale: locale,
          seed: (events) => _event(events),
        );
        final l10n = await l10nFor(locale);
        expect(find.text(l10n.eventCancelTitle), findsOneWidget);
        for (var i = 0; i < 5; i++) {
          expect(find.text(_reasonLabel(l10n, i)), findsOneWidget);
        }
        expect(_enabled(tester, _submit(l10n)), isFalse);
        expect(_enabled(tester, _keep(l10n)), isTrue);
        expectShownWhen(_reasonMatrix(l10n), false);
      });
    }

    testWidgets('"Other" asks for text and keeps submit disabled until it is '
        'typed (AC7)', (tester) async {
      await _open(tester, viewer: member, seed: (events) => _event(events));
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, find.text(l10n.eventCancelReasonOther));
      expectShownWhen(_reasonMatrix(l10n), true);
      expect(_enabled(tester, _submit(l10n)), isFalse);
      await typeInto(tester, l10n.eventCancelTextLabel, '   ');
      expect(_enabled(tester, _submit(l10n)), isFalse);
      await typeInto(tester, l10n.eventCancelTextLabel, 'The host fell ill');
      expect(_enabled(tester, _submit(l10n)), isTrue);
    });

    testWidgets('a listed reason is sent with no text and the dialog closes '
        'with the reputation answer', (tester) async {
      final opened = await _open(
        tester,
        viewer: member,
        seed: (events) => _event(events),
      );
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, find.text(l10n.eventCancelReasonWeather));
      await tapAndSettle(tester, _submit(l10n));
      final sent = sl<FakeEventCancelRemoteDataSource>().cancelled.single;
      expect(sent.reason, 'weather_or_force_majeure');
      expect(sent.text, isNull);
      expect(serverEvents.find('e-1')?.state, 'cancelled');
      expect(await opened.result, isTrue, reason: '2 joined: counted (R9)');
      expect(find.byType(EventCancelSheet), findsNothing);
    });

    testWidgets('"Other" is sent with its text', (tester) async {
      await _open(tester, viewer: member, seed: (events) => _event(events));
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, find.text(l10n.eventCancelReasonOther));
      await typeInto(tester, l10n.eventCancelTextLabel, 'The host fell ill');
      await tapAndSettle(tester, _submit(l10n));
      final sent = sl<FakeEventCancelRemoteDataSource>().cancelled.single;
      expect(sent.reason, 'other');
      expect(sent.text, 'The host fell ill');
    });

    testWidgets('with nobody joined the cancellation is not counted (A10, '
        'AC8)', (tester) async {
      final opened = await _open(
        tester,
        viewer: member,
        seed: (events) => _event(events, joined: 0),
      );
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, find.text(l10n.eventCancelReasonNotEnough));
      await tapAndSettle(tester, _submit(l10n));
      expect(await opened.result, isFalse);
    });

    testWidgets('keeping the event closes the dialog and changes nothing', (
      tester,
    ) async {
      final opened = await _open(
        tester,
        viewer: member,
        seed: (events) => _event(events),
      );
      var closedWith = true;
      unawaited(opened.result.then((value) => closedWith = value ?? false));
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, find.text(l10n.eventCancelReasonWeather));
      await tapAndSettle(tester, _keep(l10n));
      expect(find.byType(EventCancelSheet), findsNothing);
      expect(
        closedWith,
        isFalse,
        reason: 'closed with null: the event is kept',
      );
      expect(
        FakeCallControl.instance.calls(
          FakeEventCancelRemoteDataSource.cancelOp,
        ),
        0,
      );
      expect(serverEvents.find('e-1')?.state, 'published');
    });
  });

  group('who can cancel (BRQ-04 4.2: own events)', () {
    for (final viewer in [stranger, ClientViewer.guest]) {
      testWidgets('${viewer.label}: the request is refused, the dialog stays '
          'with a message and the event is not cancelled', (tester) async {
        await _open(
          tester,
          viewer: viewer,
          seed: (events) => _event(events),
        );
        final l10n = await l10nFor(const Locale('en'));
        await tapAndSettle(tester, find.text(l10n.eventCancelReasonWeather));
        await tapAndSettle(tester, _submit(l10n));
        expect(find.byType(EventCancelSheet), findsOneWidget);
        expect(serverEvents.find('e-1')?.state, 'published');
        expect(sl<FakeEventCancelRemoteDataSource>().cancelled, isEmpty);
        expect(_enabled(tester, _submit(l10n)), isTrue);
      });
    }
  });

  group('what each event status allows (BRQ-04 S3, 4.6, S8)', () {
    final cancellable = ['published', 'under_review', 'hidden'];
    for (final state in cancellable) {
      testWidgets('$state: the event can be cancelled', (tester) async {
        final opened = await _open(
          tester,
          viewer: member,
          seed: (events) => _event(events, state: state),
        );
        final l10n = await l10nFor(const Locale('en'));
        await tapAndSettle(tester, find.text(l10n.eventCancelReasonVenue));
        await tapAndSettle(tester, _submit(l10n));
        expect(serverEvents.find('e-1')?.state, 'cancelled');
        expect(await opened.result, isNotNull);
      });
    }

    final closed = {
      'cancelled': () => DateTime.now().toUtc().add(const Duration(days: 2)),
      'completed': () =>
          DateTime.now().toUtc().subtract(const Duration(days: 3)),
    };
    for (final entry in closed.entries) {
      testWidgets('${entry.key}: the dialog says it can no longer be '
          'cancelled and stays', (tester) async {
        await _open(
          tester,
          viewer: member,
          seed: (events) =>
              _event(events, state: entry.key, startAt: entry.value()),
        );
        final l10n = await l10nFor(const Locale('en'));
        await tapAndSettle(tester, find.text(l10n.eventCancelReasonVenue));
        await tapAndSettle(tester, _submit(l10n));
        expect(find.text(l10n.eventCancelNotCancellable), findsOneWidget);
        expect(find.byType(EventCancelSheet), findsOneWidget);
      });
    }

    testWidgets('a started event can no longer be cancelled', (tester) async {
      await _open(
        tester,
        viewer: member,
        seed: (events) => _event(
          events,
          startAt: DateTime.now().toUtc().subtract(const Duration(hours: 1)),
        ),
      );
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, find.text(l10n.eventCancelReasonVenue));
      await tapAndSettle(tester, _submit(l10n));
      expect(find.text(l10n.eventCancelNotCancellable), findsOneWidget);
    });

    testWidgets('a failed request keeps the dialog and the reason', (
      tester,
    ) async {
      await _open(tester, viewer: member, seed: (events) => _event(events));
      final l10n = await l10nFor(const Locale('en'));
      FakeCallControl.instance.failNext(
        FakeEventCancelRemoteDataSource.cancelOp,
      );
      await tapAndSettle(tester, find.text(l10n.eventCancelReasonVenue));
      await tapAndSettle(tester, _submit(l10n));
      expect(find.byType(EventCancelSheet), findsOneWidget);
      expect(_enabled(tester, _submit(l10n)), isTrue);
      expect(serverEvents.find('e-1')?.state, 'published');
      // Offline: the same, and a second try goes through.
      FakeCallControl.instance.failNextOffline(
        FakeEventCancelRemoteDataSource.cancelOp,
      );
      await tapAndSettle(tester, _submit(l10n));
      expect(serverEvents.find('e-1')?.state, 'published');
      await tapAndSettle(tester, _submit(l10n));
      expect(serverEvents.find('e-1')?.state, 'cancelled');
    });
  });

  group('loading shows on the submit button alone', () {
    for (final failure in [false, true]) {
      testWidgets(
        failure
            ? 'a cancellation that fails'
            : 'a cancellation that '
                  'succeeds',
        (tester) async {
          await _open(tester, viewer: member, seed: (events) => _event(events));
          final l10n = await l10nFor(const Locale('en'));
          await tapAndSettle(tester, find.text(l10n.eventCancelReasonVenue));
          await expectActionLoadsOnItsButton(
            tester,
            button: _submit(l10n),
            operation: FakeEventCancelRemoteDataSource.cancelOp,
            failWith: failure
                ? (statusCode: 500, errorCode: 'INTERNAL_ERROR')
                : null,
          );
          expect(find.byType(SnackBar), findsNothing);
        },
      );
    }

    testWidgets('while it runs, Keep the event is disabled', (tester) async {
      await _open(tester, viewer: member, seed: (events) => _event(events));
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, find.text(l10n.eventCancelReasonVenue));
      FakeCallControl.instance.hold(FakeEventCancelRemoteDataSource.cancelOp);
      await tapAndSettle(tester, _submit(l10n));
      expect(_enabled(tester, _keep(l10n)), isFalse);
      FakeCallControl.instance.release(
        FakeEventCancelRemoteDataSource.cancelOp,
      );
      await settleClient(tester);
    });
  });

  group('layout', () {
    testClientLayouts('the dialog with the "Other" text', (
      tester,
      layout,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: member);
      addTearDown(env.dispose);
      _event(serverEvents);
      final shell = await layout.pump(
        tester,
        routes: editorTestRoutes,
        path: '/base',
      );
      unawaited(shell.root.push<bool>(EventCancelRoute(eventId: 'e-1')));
      await settleClient(tester);
      final l10n = await l10nFor(layout.locale);
      await tapAndSettle(tester, find.text(l10n.eventCancelReasonOther));
      await typeInto(
        tester,
        l10n.eventCancelTextLabel,
        'Өте ұзын себеп: ' * 20,
      );
      expect(find.byType(EventCancelSheet), findsOneWidget);
    });
  });
}
