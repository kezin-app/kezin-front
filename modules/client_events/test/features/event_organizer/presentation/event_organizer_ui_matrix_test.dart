// The organizer's participants screen (BRQ-05 S2-S4, A5, A7, R2, R4, R5, R8,
// R11, AC11; specs 105-8, 105-9): who may open it, what an event status
// allows, the decisions, the release and the promotion, the loading state of
// the buttons, offline states and the layout.
import 'dart:async';

import 'package:client_events/client_events.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:shared/shared.dart';

import 'organizer_test_support.dart';

// The three lists are tabs, all kept alive: the finders see every tab, and
// [_tap] opens the tab of its target first, like the organizer does.
Finder _text(String text) => find.text(text, skipOffstage: false);

Finder _rows() => find.byType(KezinParticipantRow, skipOffstage: false);

Finder _row(String name) => find.widgetWithText(
  KezinParticipantRow,
  name,
  skipOffstage: false,
);

Finder _button(String label) =>
    find.widgetWithText(KezinButton, label, skipOffstage: false);

Finder _moreOf(String name) => find.descendant(
  of: _row(name),
  matching: find.byType(KezinIconButton, skipOffstage: false),
  skipOffstage: false,
);

Finder _tab(int index) => find
    .descendant(of: find.byType(KezinTabs), matching: find.byType(Text))
    .at(index);

int _selectedTab(WidgetTester tester) =>
    tester.widget<KezinTabs>(find.byType(KezinTabs)).selectedIndex;

/// Whether [finder] sits on the tab that is open (or above the tabs).
bool _isOnOpenTab(WidgetTester tester, Finder finder) =>
    Visibility.of(tester.element(finder));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  for (var tab = 0; tab < 3 && !_isOnOpenTab(tester, finder); tab++) {
    await tester.tap(_tab(tab));
    await settleClient(tester);
  }
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await settleClient(tester);
}

/// What each viewer sees of the screen. The server lets the organizer of
/// the event in; a guest and every other user get a refusal, so no list
/// shows and every section says it did not load (BRQ-04 4.2: the organizer's
/// view of an event is the organizer's).
List<ShownWhen<ClientViewer>> _viewerMatrix(ClientEventsLocalizations l10n) => [
  ShownWhen(
    'the pending request with Approve and Decline',
    brq: 'BRQ-05 S2 step 2, R5',
    when: {organizer},
    finder: () => _row(requesterName),
  ),
  ShownWhen(
    'Approve button',
    brq: 'BRQ-05 S2 step 2',
    when: {organizer},
    finder: () => _button(l10n.eventRequestsApprove),
  ),
  ShownWhen(
    'Decline button',
    brq: 'BRQ-05 S2 step 2',
    when: {organizer},
    finder: () => _button(l10n.eventRequestsDecline),
  ),
  ShownWhen(
    'the confirmed participant',
    brq: 'BRQ-05 S4 step 2, R11',
    when: {organizer},
    finder: () => _row(confirmedName),
  ),
  ShownWhen(
    'the unconfirmed participant',
    brq: 'BRQ-05 S4 step 2, R11',
    when: {organizer},
    finder: () => _row(unconfirmedName),
  ),
  ShownWhen(
    'the waitlisted person',
    brq: 'BRQ-05 S3, R4',
    when: {organizer},
    finder: () => _row(waitlistedName),
  ),
  ShownWhen(
    'the requests load error',
    brq: "BRQ-04 4.2 (organizer view is the organizer's)",
    when: {otherUser, ClientViewer.guest},
    finder: () => _text(l10n.eventRequestsLoadError),
  ),
  ShownWhen(
    'the roster load error',
    brq: "BRQ-04 4.2 (organizer view is the organizer's)",
    when: {otherUser, ClientViewer.guest},
    finder: () => _text(l10n.eventRosterLoadError),
  ),
];

enum _Status {
  published,
  full,
  started,
  completed,
  cancelled,
  underReview,
  returnedToDraft,
}

FakeOrganizerEvent _seedStatus(FakeOrganizerEvents events, _Status status) {
  final event = switch (status) {
    _Status.published => events.seed(startAt: beforeReleaseWindow()),
    _Status.full => events.seed(capacity: 2, startAt: beforeReleaseWindow()),
    _Status.started => events.seed(startAt: alreadyStarted()),
    _Status.completed => events.seed(
      state: 'completed',
      startAt: DateTime.now().toUtc().subtract(const Duration(days: 3)),
    ),
    _Status.cancelled => events.seed(
      state: 'cancelled',
      startAt: beforeReleaseWindow(),
    ),
    _Status.underReview => events.seed(
      state: 'under_review',
      startAt: beforeReleaseWindow(),
    ),
    _Status.returnedToDraft => events.seed(
      state: 'draft',
      returnReason: 'Add a clearer description',
      startAt: beforeReleaseWindow(),
    ),
  };
  if (status != _Status.underReview && status != _Status.returnedToDraft) {
    seedPeople(event);
  }
  return event;
}

/// What each event status allows the organizer to decide. Pending requests
/// are decided only while the event is open (BRQ-05 A7, R3: they expire at
/// the start and on a cancellation; spec 105-8: the server lists none then);
/// an event nobody could join yet has no people (BRQ-04 S4, A11).
List<ShownWhen<_Status>> _statusMatrix(ClientEventsLocalizations l10n) => [
  ShownWhen(
    'the pending request with Approve and Decline',
    brq: 'BRQ-05 S2 step 2, A7, R3',
    when: {_Status.published, _Status.full},
    finder: () => _row(requesterName),
  ),
  ShownWhen(
    'Approve button',
    brq: 'BRQ-05 S2 step 2, A7',
    when: {_Status.published, _Status.full},
    finder: () => _button(l10n.eventRequestsApprove),
  ),
  ShownWhen(
    'Decline button',
    brq: 'BRQ-05 S2 step 2, A7',
    when: {_Status.published, _Status.full},
    finder: () => _button(l10n.eventRequestsDecline),
  ),
  ShownWhen(
    'the empty requests text',
    brq: 'BRQ-05 A7 (no pending requests after the start or a cancellation)',
    when: {
      _Status.started,
      _Status.completed,
      _Status.cancelled,
      _Status.underReview,
      _Status.returnedToDraft,
    },
    finder: () => _text(l10n.eventRequestsEmpty),
  ),
  ShownWhen(
    'the nobody-joined text',
    brq: 'BRQ-04 S4, A11 (an unpublished event has no participants)',
    when: {_Status.underReview, _Status.returnedToDraft},
    finder: () => _text(l10n.eventRosterEmpty),
  ),
  ShownWhen(
    'the empty waitlist text',
    brq: 'BRQ-04 S4, A11 (an unpublished event has no waitlist)',
    when: {_Status.underReview, _Status.returnedToDraft},
    finder: () => _text(l10n.eventWaitlistEmpty),
  ),
];

void main() {
  group('who may open the participants screen', () {
    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      for (final viewer in organizerViewers) {
        testWidgets('${viewer.label} in ${locale.languageCode}', (
          tester,
        ) async {
          await pumpOrganizerScreen(
            tester,
            viewer: viewer,
            locale: locale,
            seed: (events) => seedPeople(events.seed(authorId: 'user-1')),
          );
          final l10n = await l10nOf(locale);
          expectShownWhen(_viewerMatrix(l10n), viewer);
          if (viewer != organizer) {
            expect(
              _rows(),
              findsNothing,
              reason: '$viewer must never see a person of the event',
            );
          }
        });
      }
    }

    testWidgets('a signed-in user with an unverified phone who organizes the '
        'event still sees the lists', (tester) async {
      await pumpOrganizerScreen(
        tester,
        viewer: const ClientViewer.signedIn(phoneVerified: false),
        seed: (events) => seedPeople(events.seed()),
      );
      // The phone check guards publishing only (BRQ-04 4.3), not the people
      // of an own event.
      expect(_row(requesterName), findsOneWidget);
    });
  });

  group('event status', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final status in _Status.values) {
        testWidgets('${status.name} in ${locale.languageCode}', (tester) async {
          await pumpOrganizerScreen(
            tester,
            viewer: organizer,
            locale: locale,
            seed: (events) => _seedStatus(events, status),
          );
          final l10n = await l10nOf(locale);
          expectShownWhen(_statusMatrix(l10n), status);
        });
      }
    }
  });

  group('the roster and the waitlist of a running event (BRQ-05 S3, S4)', () {
    for (final status in [_Status.published, _Status.full, _Status.started]) {
      testWidgets('${status.name}: the counts, the people and the waitlist', (
        tester,
      ) async {
        await pumpOrganizerScreen(
          tester,
          viewer: organizer,
          seed: (events) => _seedStatus(events, status),
        );
        final l10n = await l10nOf(const Locale('en'));
        expect(_text(l10n.eventRosterCounts(1, 1)), findsOneWidget);
        expect(_row(confirmedName), findsOneWidget);
        expect(_row(unconfirmedName), findsOneWidget);
        expect(_row(waitlistedName), findsOneWidget);
      });
    }
  });

  group('the release of unconfirmed seats (BRQ-05 R8, AC11)', () {
    final cases =
        <
          ({
            String name,
            DateTime Function() start,
            bool unconfirmed,
            bool shown,
          })
        >[
          (
            name: 'more than 2 hours before the start',
            start: beforeReleaseWindow,
            unconfirmed: true,
            shown: false,
          ),
          (
            name: '1 hour before the start with someone unconfirmed',
            start: inReleaseWindow,
            unconfirmed: true,
            shown: true,
          ),
          (
            name: '1 hour before the start with everyone confirmed',
            start: inReleaseWindow,
            unconfirmed: false,
            shown: false,
          ),
          (
            name: 'after the start',
            start: alreadyStarted,
            unconfirmed: true,
            shown: false,
          ),
        ];
    for (final item in cases) {
      testWidgets(
        '${item.name}: the button is ${item.shown ? 'shown' : 'absent'}',
        (tester) async {
          final start = item.start();
          await pumpOrganizerScreen(
            tester,
            viewer: organizer,
            startAt: start,
            seed: (events) {
              final event = events.seed(startAt: start);
              seedPeople(event, requests: false, waitlist: false);
              if (!item.unconfirmed) {
                event.roster.removeWhere((p) => p.confirmation != 'confirmed');
              }
            },
          );
          final l10n = await l10nOf(const Locale('en'));
          expect(
            _button(l10n.eventReleaseAction),
            item.shown ? findsOneWidget : findsNothing,
          );
        },
      );
    }

    testWidgets('keeping them in the dialog changes nothing and sends no '
        'request', (tester) async {
      final start = inReleaseWindow();
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        startAt: start,
        seed: (events) => seedPeople(events.seed(startAt: start)),
      );
      final l10n = await l10nOf(const Locale('en'));
      await _tap(tester, _button(l10n.eventReleaseAction));
      expect(_text(l10n.eventReleaseTitle), findsOneWidget);
      await _tap(tester, _button(l10n.eventReleaseCancel));
      expect(_text(l10n.eventReleaseTitle), findsNothing);
      expect(
        FakeCallControl.instance.calls(
          FakeEventRosterRemoteDataSource.releaseOp,
        ),
        0,
      );
      expect(_row(unconfirmedName), findsOneWidget);
    });

    testWidgets(
      'releasing frees the seats: the roster reads again, the '
      'released take their place on the waitlist and a snackbar counts them',
      (
        tester,
      ) async {
        final start = inReleaseWindow();
        await pumpOrganizerScreen(
          tester,
          viewer: organizer,
          startAt: start,
          seed: (events) => seedPeople(
            events.seed(startAt: start, capacity: 2),
            requests: false,
          ),
        );
        final l10n = await l10nOf(const Locale('en'));
        await _tap(tester, _button(l10n.eventReleaseAction));
        await _tap(tester, _button(l10n.eventReleaseConfirm));
        await settleClient(tester);
        expect(_text(l10n.eventReleaseDone(1)), findsOneWidget);
        // The server moved the unconfirmed person to the waitlist (BRQ-05 R8):
        // the screen shows the current people, not the ones it read before.
        expect(_row(unconfirmedName), findsOneWidget);
        expect(
          tester.widget<KezinParticipantRow>(_row(unconfirmedName)).role,
          KezinParticipantRole.waitlisted,
        );
      },
    );

    testWidgets('the server refusing an early release says when it opens', (
      tester,
    ) async {
      final start = inReleaseWindow();
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        startAt: start,
        seed: (events) => seedPeople(events.seed(startAt: start)),
      );
      FakeCallControl.instance.failNext(
        FakeEventRosterRemoteDataSource.releaseOp,
        statusCode: 409,
        errorCode: 'RELEASE_NOT_YET_ALLOWED',
      );
      final l10n = await l10nOf(const Locale('en'));
      await _tap(tester, _button(l10n.eventReleaseAction));
      await _tap(tester, _button(l10n.eventReleaseConfirm));
      expect(_text(l10n.eventReleaseNotYet), findsOneWidget);
    });
  });

  group('deciding join requests (BRQ-05 S2, A5, A7)', () {
    testWidgets('approve on an open event: the row leaves, a snackbar names '
        'the person and the roster shows them', (tester) async {
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        seed: (events) =>
            seedPeople(events.seed(startAt: beforeReleaseWindow())),
      );
      final l10n = await l10nOf(const Locale('en'));
      await _tap(tester, _button(l10n.eventRequestsApprove));
      expect(
        _text(l10n.eventRequestsApproved(requesterName)),
        findsOneWidget,
      );
      expect(_button(l10n.eventRequestsApprove), findsNothing);
      expect(_text(l10n.eventRequestsEmpty), findsOneWidget);
      // They joined: the roster of the same screen counts them (S4 step 2).
      expect(_row(requesterName), findsOneWidget);
      expect(_text(l10n.eventRosterCounts(1, 2)), findsOneWidget);
    });

    testWidgets('approve on a full event: the person goes to the top of the '
        'waitlist, which shows them', (tester) async {
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        seed: (events) => seedPeople(
          events.seed(capacity: 2, startAt: beforeReleaseWindow()),
        ),
      );
      final l10n = await l10nOf(const Locale('en'));
      await _tap(tester, _button(l10n.eventRequestsApprove));
      expect(
        _text(l10n.eventRequestsApprovedWaitlist(requesterName)),
        findsOneWidget,
      );
      expect(_row(requesterName), findsOneWidget);
      final waitlist = tester.widgetList<KezinParticipantRow>(
        find.byWidgetPredicate(
          (w) =>
              w is KezinParticipantRow &&
              w.role == KezinParticipantRole.waitlisted,
          skipOffstage: false,
        ),
      );
      expect(waitlist.first.name, requesterName);
      expect(waitlist.first.position, 1);
    });

    testWidgets('decline: the row leaves and nobody joins', (tester) async {
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        seed: (events) =>
            seedPeople(events.seed(startAt: beforeReleaseWindow())),
      );
      final l10n = await l10nOf(const Locale('en'));
      await _tap(tester, _button(l10n.eventRequestsDecline));
      expect(
        _text(l10n.eventRequestsDeclined(requesterName)),
        findsOneWidget,
      );
      expect(_row(requesterName), findsNothing);
      expect(_text(l10n.eventRosterCounts(1, 1)), findsOneWidget);
    });

    testWidgets('a request decided meanwhile reloads the list', (tester) async {
      late FakeOrganizerEvent event;
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        seed: (events) => event = seedPeople(
          events.seed(startAt: beforeReleaseWindow()),
        ),
      );
      final l10n = await l10nOf(const Locale('en'));
      event.requests.clear();
      await _tap(tester, _button(l10n.eventRequestsApprove));
      expect(_row(requesterName), findsNothing);
      expect(_text(l10n.eventRequestsEmpty), findsOneWidget);
    });

    testWidgets('an event that started meanwhile says requests can no longer '
        'be decided', (tester) async {
      late FakeOrganizerEvent event;
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        seed: (events) => event = seedPeople(
          events.seed(startAt: beforeReleaseWindow()),
        ),
      );
      final l10n = await l10nOf(const Locale('en'));
      event.startAt = alreadyStarted();
      await _tap(tester, _button(l10n.eventRequestsApprove));
      expect(_text(l10n.eventRequestsClosed), findsOneWidget);
    });

    testWidgets('while one decision runs, its row sends no second request', (
      tester,
    ) async {
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        seed: (events) =>
            seedPeople(events.seed(startAt: beforeReleaseWindow())),
      );
      final l10n = await l10nOf(const Locale('en'));
      FakeCallControl.instance.hold(FakeJoinRequestRemoteDataSource.approveOp);
      await _tap(tester, _button(l10n.eventRequestsApprove));
      await _tap(tester, _button(l10n.eventRequestsApprove));
      await _tap(tester, _button(l10n.eventRequestsDecline));
      expect(
        FakeCallControl.instance.calls(
          FakeJoinRequestRemoteDataSource.approveOp,
        ),
        1,
      );
      expect(
        FakeCallControl.instance.calls(
          FakeJoinRequestRemoteDataSource.declineOp,
        ),
        0,
      );
      FakeCallControl.instance.release(
        FakeJoinRequestRemoteDataSource.approveOp,
      );
      await settleClient(tester);
    });

    testWidgets('a failed decision keeps the row and says so', (tester) async {
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        seed: (events) =>
            seedPeople(events.seed(startAt: beforeReleaseWindow())),
      );
      final l10n = await l10nOf(const Locale('en'));
      FakeCallControl.instance.failNext(
        FakeJoinRequestRemoteDataSource.approveOp,
      );
      await _tap(tester, _button(l10n.eventRequestsApprove));
      expect(_row(requesterName), findsOneWidget);
      expect(
        _text(l10n.eventRequestsApproved(requesterName)),
        findsNothing,
      );
    });

    for (final decline in [false, true]) {
      for (final failure in [false, true]) {
        testWidgets(
          '${decline ? 'Decline' : 'Approve'} shows the loading state of '
          'the pressed button alone${failure ? ', the request fails' : ''}',
          (tester) async {
            await pumpOrganizerScreen(
              tester,
              viewer: organizer,
              seed: (events) =>
                  seedPeople(events.seed(startAt: beforeReleaseWindow())),
            );
            final l10n = await l10nOf(const Locale('en'));
            await expectActionLoadsOnItsButton(
              tester,
              button: _button(
                decline ? l10n.eventRequestsDecline : l10n.eventRequestsApprove,
              ),
              operation: decline
                  ? FakeJoinRequestRemoteDataSource.declineOp
                  : FakeJoinRequestRemoteDataSource.approveOp,
              failWith: failure
                  ? (statusCode: 500, errorCode: 'INTERNAL_ERROR')
                  : null,
            );
          },
        );
      }
    }
  });

  group('the waitlist (BRQ-05 S3, A5, R4, R5)', () {
    testWidgets('promotion cancelled in the dialog sends nothing', (
      tester,
    ) async {
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        seed: (events) => seedPeople(
          events.seed(capacity: 5, startAt: beforeReleaseWindow()),
        ),
      );
      final l10n = await l10nOf(const Locale('en'));
      await _tap(tester, _moreOf(waitlistedName));
      expect(
        _text(l10n.eventWaitlistPromoteTitle(waitlistedName)),
        findsOneWidget,
      );
      await _tap(tester, _button(l10n.eventReleaseCancel));
      expect(
        FakeCallControl.instance.calls(
          FakeEventRosterRemoteDataSource.promoteOp,
        ),
        0,
      );
      expect(_row(waitlistedName), findsOneWidget);
    });

    testWidgets('promotion into a free seat moves the person to the roster', (
      tester,
    ) async {
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        seed: (events) => seedPeople(
          events.seed(capacity: 5, startAt: beforeReleaseWindow()),
        ),
      );
      final l10n = await l10nOf(const Locale('en'));
      await _tap(tester, _moreOf(waitlistedName));
      await _tap(tester, _button(l10n.eventWaitlistPromote));
      expect(
        _text(l10n.eventWaitlistPromoted(waitlistedName)),
        findsOneWidget,
      );
      expect(_text(l10n.eventWaitlistEmpty), findsOneWidget);
      expect(_text(l10n.eventRosterCounts(1, 2)), findsOneWidget);
    });

    testWidgets('promotion with no free seat says so', (tester) async {
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        seed: (events) => seedPeople(
          events.seed(capacity: 2, startAt: beforeReleaseWindow()),
        ),
      );
      final l10n = await l10nOf(const Locale('en'));
      await _tap(tester, _moreOf(waitlistedName));
      await _tap(tester, _button(l10n.eventWaitlistPromote));
      expect(_text(l10n.eventWaitlistFull), findsOneWidget);
      expect(_row(waitlistedName), findsOneWidget);
    });

    testWidgets('promotion after the start says nobody can be promoted', (
      tester,
    ) async {
      late FakeOrganizerEvent event;
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        seed: (events) => event = seedPeople(
          events.seed(capacity: 5, startAt: beforeReleaseWindow()),
        ),
      );
      final l10n = await l10nOf(const Locale('en'));
      event.startAt = alreadyStarted();
      await _tap(tester, _moreOf(waitlistedName));
      await _tap(tester, _button(l10n.eventWaitlistPromote));
      expect(_text(l10n.eventWaitlistClosed), findsOneWidget);
    });

    for (final failure in [false, true]) {
      testWidgets(
        'More shows the loading state of the promoted person alone'
        '${failure ? ', the request fails' : ''}',
        (tester) async {
          await pumpOrganizerScreen(
            tester,
            viewer: organizer,
            seed: (events) => seedPeople(
              events.seed(capacity: 5, startAt: beforeReleaseWindow()),
            ),
          );
          final l10n = await l10nOf(const Locale('en'));
          final calls = FakeCallControl.instance;
          const op = FakeEventRosterRemoteDataSource.promoteOp;
          final more = _moreOf(waitlistedName);
          final sizeBefore = tester.getSize(more);
          calls.hold(op);
          if (failure) calls.failNext(op);
          // The confirmation starts the request, so More shows the state.
          await _tap(tester, more);
          await _tap(tester, _button(l10n.eventWaitlistPromote));
          expect(calls.calls(op), 1);
          expect(isLoadingAction(tester.widget(more)), isTrue);
          expect(findLoadingActions(), findsOneWidget);
          expect(tester.getSize(more), sizeBefore);
          await tester.tap(more, warnIfMissed: false);
          await tester.pump();
          expect(calls.calls(op), 1, reason: 'a second tap sends nothing');
          calls.release(op);
          await settleClient(tester);
          expect(findLoadingActions(), findsNothing);
        },
      );
    }
  });

  group('loading shows on the release button alone', () {
    Future<void> openReleaseDialog(WidgetTester tester) async {
      final start = inReleaseWindow();
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        startAt: start,
        seed: (events) =>
            seedPeople(events.seed(startAt: start), requests: false),
      );
    }

    for (final failure in [false, true]) {
      testWidgets(
        failure ? 'a release that fails' : 'a release that succeeds',
        (tester) async {
          await openReleaseDialog(tester);
          final l10n = await l10nOf(const Locale('en'));
          final release = _button(l10n.eventReleaseAction);
          // The button asks for confirmation first; the request starts with
          // the confirmation, so the dialog is answered before the check.
          final calls = FakeCallControl.instance;
          final sizeBefore = tester.getSize(release);
          calls.hold(FakeEventRosterRemoteDataSource.releaseOp);
          if (failure) {
            calls.failNext(FakeEventRosterRemoteDataSource.releaseOp);
          }
          await _tap(tester, release);
          await _tap(tester, _button(l10n.eventReleaseConfirm));
          expect(calls.calls(FakeEventRosterRemoteDataSource.releaseOp), 1);
          expect(release, findsOneWidget);
          expect(isLoadingAction(tester.widget(release)), isTrue);
          expect(findLoadingActions(), findsOneWidget);
          expect(tester.getSize(release), sizeBefore);
          expect(
            find.descendant(
              of: release,
              matching: find.byType(CircularProgressIndicator),
            ),
            findsOneWidget,
          );
          // A second tap sends no second request.
          await tester.tap(release, warnIfMissed: false);
          await tester.pump();
          expect(calls.calls(FakeEventRosterRemoteDataSource.releaseOp), 1);
          calls.release(FakeEventRosterRemoteDataSource.releaseOp);
          await settleClient(tester);
          expect(findLoadingActions(), findsNothing);
        },
      );
    }
  });

  group('screen states', () {
    testWidgets('a first load that fails offline shows three retry buttons and '
        'no list', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: organizer);
      addTearDown(env.dispose);
      seedPeople(serverEvents.seed(startAt: beforeReleaseWindow()));
      [
        FakeJoinRequestRemoteDataSource.listOp,
        FakeEventRosterRemoteDataSource.rosterOp,
        FakeEventRosterRemoteDataSource.waitlistOp,
      ].forEach(FakeCallControl.instance.failNextOffline);
      final shell = await pumpClientRoutes(
        tester,
        routes: clientEventsOrganizerRoutes,
        path: '/blank',
      );
      unawaited(shell.root.push(EventOrganizerRoute(eventId: 'e-1')));
      await settleClient(tester);
      final l10n = await l10nOf(const Locale('en'));
      expect(_text(l10n.eventRequestsLoadError), findsOneWidget);
      expect(_text(l10n.eventRosterLoadError), findsNWidgets(2));
      expect(_rows(), findsNothing);
      // Retrying the requests brings back only the requests.
      await _tap(tester, _button(l10n.eventRequestsRetry).first);
      expect(_row(requesterName), findsOneWidget);
      expect(_text(l10n.eventRequestsLoadError), findsNothing);
      expect(_text(l10n.eventRosterLoadError), findsNWidgets(2));
    });

    testWidgets('the first load shows a skeleton while the lists are read', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: organizer);
      addTearDown(env.dispose);
      seedPeople(serverEvents.seed(startAt: beforeReleaseWindow()));
      FakeCallControl.instance.hold(FakeJoinRequestRemoteDataSource.listOp);
      final shell = await pumpClientRoutes(
        tester,
        routes: clientEventsOrganizerRoutes,
        path: '/blank',
      );
      unawaited(shell.root.push(EventOrganizerRoute(eventId: 'e-1')));
      await settleClient(tester);
      expect(find.byType(KezinSkeleton, skipOffstage: false), findsWidgets);
      FakeCallControl.instance.release(FakeJoinRequestRemoteDataSource.listOp);
      await settleClient(tester);
      expect(_row(requesterName), findsOneWidget);
    });

    testWidgets('an event without anything shows the three empty texts', (
      tester,
    ) async {
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        seed: (events) => events.seed(startAt: beforeReleaseWindow()),
      );
      final l10n = await l10nOf(const Locale('en'));
      expect(_text(l10n.eventRequestsEmpty), findsOneWidget);
      expect(_text(l10n.eventRosterEmpty), findsOneWidget);
      expect(_text(l10n.eventWaitlistEmpty), findsOneWidget);
    });
  });

  group('the tabs', () {
    testWidgets('open on the requests while some wait, with the counts', (
      tester,
    ) async {
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        seed: (events) =>
            seedPeople(events.seed(startAt: beforeReleaseWindow())),
      );
      final l10n = await l10nOf(const Locale('en'));
      expect(_selectedTab(tester), 0);
      expect(find.text('${l10n.eventRequestsTab} 1'), findsOneWidget);
      expect(find.text('${l10n.eventRosterTab} 2'), findsOneWidget);
      expect(find.text('${l10n.eventWaitlistTab} 1'), findsOneWidget);
    });

    testWidgets('open on the participants when no request waits', (
      tester,
    ) async {
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        seed: (events) => seedPeople(
          events.seed(startAt: beforeReleaseWindow()),
          requests: false,
        ),
      );
      final l10n = await l10nOf(const Locale('en'));
      expect(_selectedTab(tester), 1);
      expect(find.text(l10n.eventRequestsTab), findsOneWidget);
    });

    testWidgets('deciding the last request keeps its tab open', (tester) async {
      await pumpOrganizerScreen(
        tester,
        viewer: organizer,
        seed: (events) =>
            seedPeople(events.seed(startAt: beforeReleaseWindow())),
      );
      final l10n = await l10nOf(const Locale('en'));
      await _tap(tester, _button(l10n.eventRequestsApprove));
      expect(_selectedTab(tester), 0);
    });
  });

  group('layout', () {
    testClientLayouts('participants screen with long names', (
      tester,
      layout,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: organizer);
      addTearDown(env.dispose);
      final start = inReleaseWindow();
      final event = serverEvents.seed(startAt: start);
      for (var i = 0; i < 3; i++) {
        event.requests.add(
          FakeOrganizerPerson(
            id: 'req-$i',
            name: 'Аружан Нурсултанқызы Әбдірахманова-Жумабекова $i',
          ),
        );
        event.roster.add(
          FakeOrganizerPerson(
            id: 'p-$i',
            name: 'Бекзат Мұратұлы Сейдахметов-Оразбаев $i',
            confirmation: i == 0 ? 'confirmed' : 'none',
          ),
        );
        event.waitlist.add(
          FakeOrganizerPerson(
            id: 'w-$i',
            name: 'Жансая Қайратқызы Тұрсынбекова-Алтынбекова $i',
          ),
        );
      }
      final shell = await layout.pump(
        tester,
        routes: clientEventsOrganizerRoutes,
        path: '/blank',
      );
      unawaited(
        shell.root.push(EventOrganizerRoute(eventId: 'e-1', startAt: start)),
      );
      await settleClient(tester);
      expect(_rows(), findsWidgets);
    });
  });
}
