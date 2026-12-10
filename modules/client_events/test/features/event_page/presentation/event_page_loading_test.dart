import 'package:client_test_support/client_test_support.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/event_page_ui_support.dart';

const _member = ClientViewer.signedIn();
const _en = Locale('en');
const _failure = (statusCode: 500, errorCode: 'INTERNAL_ERROR');
const _full = (statusCode: 409, errorCode: 'EVENT_FULL');

/// The loading-button rule for every action button of the event page: the
/// progress of an action shows as the loading state of the button that started
/// it, nowhere else (project design rules). Each action is pinned for a
/// success and for a failure.
void main() {
  final l10n = l10nOf(_en);

  group('Join', () {
    testWidgets('an Open event: success', (tester) async {
      await openEventPage(tester, viewer: _member);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventActionJoin),
        operation: FakeParticipationRemoteDataSource.joinOp,
      );
      expect(textOf(l10n.eventActionGoing), findsOneWidget);
    });

    testWidgets('an Approval event (a request): success', (tester) async {
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(joinPolicy: 'approval'),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventActionJoin),
        operation: FakeParticipationRemoteDataSource.joinOp,
      );
      expect(textOf(l10n.eventActionRequested), findsOneWidget);
    });

    testWidgets('failure: the button returns to normal', (tester) async {
      await openEventPage(tester, viewer: _member);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventActionJoin),
        operation: FakeParticipationRemoteDataSource.joinOp,
        failWith: _failure,
      );
      expect(buttonLabelled(l10n.eventActionJoin), findsOneWidget);
    });

    testWidgets('failure: the event filled up', (tester) async {
      await openEventPage(tester, viewer: _member);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventActionJoin),
        operation: FakeParticipationRemoteDataSource.joinOp,
        failWith: _full,
      );
    });
  });

  group('Join waitlist', () {
    Future<void> open(WidgetTester tester) => openEventPage(
      tester,
      viewer: _member,
      seed: (world) => world.seedEvent(full: true),
    );

    testWidgets('success', (tester) async {
      await open(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventActionJoinWaitlist),
        operation: FakeParticipationRemoteDataSource.joinWaitlistOp,
      );
      expect(buttonLabelled(l10n.eventActionLeaveWaitlist), findsOneWidget);
    });

    testWidgets('failure', (tester) async {
      await open(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventActionJoinWaitlist),
        operation: FakeParticipationRemoteDataSource.joinWaitlistOp,
        failWith: _failure,
      );
      expect(buttonLabelled(l10n.eventActionJoinWaitlist), findsOneWidget);
    });
  });

  group('Cancel request', () {
    Future<void> open(WidgetTester tester) => openEventPage(
      tester,
      viewer: _member,
      seed: (world) => world.seedEvent(
        joinPolicy: 'approval',
        relation: FakeEventRelation.pending,
      ),
    );

    testWidgets('success', (tester) async {
      await open(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventActionCancelRequest),
        operation: FakeParticipationRemoteDataSource.cancelJoinRequestOp,
      );
      expect(buttonLabelled(l10n.eventActionJoin), findsOneWidget);
    });

    testWidgets('failure', (tester) async {
      await open(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventActionCancelRequest),
        operation: FakeParticipationRemoteDataSource.cancelJoinRequestOp,
        failWith: _failure,
      );
      expect(buttonLabelled(l10n.eventActionCancelRequest), findsOneWidget);
    });
  });

  group('Leave waitlist', () {
    Future<void> open(WidgetTester tester) => openEventPage(
      tester,
      viewer: _member,
      seed: (world) =>
          world.seedEvent(full: true, relation: FakeEventRelation.waitlisted),
    );

    testWidgets('success', (tester) async {
      await open(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventActionLeaveWaitlist),
        operation: FakeParticipationRemoteDataSource.leaveWaitlistOp,
      );
      expect(buttonLabelled(l10n.eventActionJoinWaitlist), findsOneWidget);
    });

    testWidgets('failure', (tester) async {
      await open(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventActionLeaveWaitlist),
        operation: FakeParticipationRemoteDataSource.leaveWaitlistOp,
        failWith: _failure,
      );
      expect(buttonLabelled(l10n.eventActionLeaveWaitlist), findsOneWidget);
    });
  });

  group("I'm coming", () {
    Future<void> open(WidgetTester tester, {bool reset = false}) =>
        openEventPage(
          tester,
          viewer: _member,
          seed: (world) =>
              world
                      .seedEvent(
                        relation: FakeEventRelation.going,
                        startAt: world.now().add(const Duration(hours: 10)),
                      )
                      .confirmationReset =
                  reset,
        );

    testWidgets('success', (tester) async {
      await open(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventActionConfirm),
        operation: FakeParticipationRemoteDataSource.confirmAttendanceOp,
      );
      expect(textOf(l10n.eventActionGoingConfirmed), findsOneWidget);
    });

    testWidgets('failure', (tester) async {
      await open(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventActionConfirm),
        operation: FakeParticipationRemoteDataSource.confirmAttendanceOp,
        failWith: _failure,
      );
      expect(buttonLabelled(l10n.eventActionConfirm), findsOneWidget);
    });

    testWidgets('Confirm again after a change: success', (tester) async {
      await open(tester, reset: true);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventActionReconfirm),
        operation: FakeParticipationRemoteDataSource.confirmAttendanceOp,
      );
    });
  });

  group('Leave (after the confirmation Dialog)', () {
    Future<void> openAndConfirm(
      WidgetTester tester, {
      required bool fail,
    }) async {
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(relation: FakeEventRelation.going),
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionLeave));
      final calls = FakeCallControl.instance
        ..hold(FakeParticipationRemoteDataSource.leaveOp);
      if (fail) {
        calls.failNext(
          FakeParticipationRemoteDataSource.leaveOp,
        );
      }
      await tester.tap(buttonLabelled(l10n.eventLeaveConfirm).last);
      await tester.pump();
      // The Dialog closes; its exit animation ends.
      await tester.pump(const Duration(milliseconds: 500));
      // The dialog is closed; the page's own Leave button carries the load.
      final button = buttonLabelled(l10n.eventActionLeave);
      expect(button, findsOneWidget);
      expect(isLoadingAction(tester.widget(button)), isTrue);
      expect(findLoadingActions(), findsOneWidget);
      expect(callsOf(FakeParticipationRemoteDataSource.leaveOp), 1);
      await tester.tap(button, warnIfMissed: false);
      await tester.pump();
      expect(find.byType(ModalBarrier).evaluate().length, lessThan(3));
      expect(callsOf(FakeParticipationRemoteDataSource.leaveOp), 1);
      calls.release(FakeParticipationRemoteDataSource.leaveOp);
      await settleClient(tester);
    }

    testWidgets('success: the button alone loads, then the seat is given up', (
      tester,
    ) async {
      await openAndConfirm(tester, fail: false);
      expect(findLoadingActions(), findsNothing);
      expect(buttonLabelled(l10n.eventActionJoin), findsOneWidget);
    });

    testWidgets('failure: the button returns to normal', (tester) async {
      await openAndConfirm(tester, fail: true);
      expect(findLoadingActions(), findsNothing);
      expect(buttonLabelled(l10n.eventActionLeave), findsOneWidget);
      expect(snackbar, findsOneWidget);
    });
  });

  group('Add to calendar', () {
    Future<void> open(WidgetTester tester) => openEventPage(
      tester,
      viewer: _member,
      seed: (world) => world.seedEvent(relation: FakeEventRelation.going),
    );

    testWidgets('success', (tester) async {
      await open(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventCalendarAdd),
        operation: FakeDeviceCalendar.addOp,
      );
    });

    testWidgets('failure', (tester) async {
      await open(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventCalendarAdd),
        operation: FakeDeviceCalendar.addOp,
        failWith: _failure,
      );
    });
  });

  group('the invitation notice', () {
    FakeEvent seedInvited(FakeEventWorld world) =>
        world.seedEvent()
          ..invitation = (
            invitationId: 'inv-1',
            senderId: 'u-30',
            senderName: 'Aigerim Sadykova',
          );

    testWidgets('Decline: success', (tester) async {
      await openEventPage(tester, viewer: _member, seed: seedInvited);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.invitationDecline),
        operation: FakeInvitationRemoteDataSource.declineInvitationOp,
      );
    });

    testWidgets('Decline: failure', (tester) async {
      await openEventPage(tester, viewer: _member, seed: seedInvited);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.invitationDecline),
        operation: FakeInvitationRemoteDataSource.declineInvitationOp,
        failWith: _failure,
      );
      expect(buttonLabelled(l10n.invitationDecline), findsOneWidget);
    });

    testWidgets('Report: success', (tester) async {
      await openEventPage(tester, viewer: _member, seed: seedInvited);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.invitationReport),
        operation: FakeInvitationRemoteDataSource.reportInvitationSpamOp,
      );
    });

    testWidgets('Report: failure', (tester) async {
      await openEventPage(tester, viewer: _member, seed: seedInvited);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.invitationReport),
        operation: FakeInvitationRemoteDataSource.reportInvitationSpamOp,
        failWith: _failure,
      );
      expect(buttonLabelled(l10n.invitationReport), findsOneWidget);
    });
  });

  group('Retry of the page load', () {
    testWidgets('success: the Retry button alone loads, then the page opens', (
      tester,
    ) async {
      await openEventPage(
        tester,
        viewer: _member,
        arrange: () => FakeCallControl.instance.failNext(
          FakeEventPageRemoteDataSource.getEventOp,
        ),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventPageRetry),
        operation: FakeEventPageRemoteDataSource.getEventOp,
      );
      expect(find.text('Sunday hike to Kok-Zhailau'), findsWidgets);
    });

    testWidgets('failure: the error stays', (tester) async {
      await openEventPage(
        tester,
        viewer: _member,
        arrange: () => FakeCallControl.instance.failNext(
          FakeEventPageRemoteDataSource.getEventOp,
        ),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.eventPageRetry),
        operation: FakeEventPageRemoteDataSource.getEventOp,
        failWith: _failure,
      );
      expect(buttonLabelled(l10n.eventPageRetry), findsOneWidget);
    });
  });

  group('Save (an optimistic icon by spec 104.8, no progress shown)', () {
    testWidgets('the icon flips at once, a second tap is dropped, nothing '
        'else loads', (tester) async {
      await openEventPage(tester, viewer: _member);
      final calls = FakeCallControl.instance
        ..hold(FakeEventSaveRepository.setSavedOp);
      await tester.tap(iconButtonLabelled(l10n.eventSaveAdd));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(iconButtonLabelled(l10n.eventSaveRemove), findsOneWidget);
      await tester.tap(iconButtonLabelled(l10n.eventSaveRemove));
      await tester.pump();
      expect(callsOf(FakeEventSaveRepository.setSavedOp), 1);
      expect(findLoadingActions(), findsNothing);
      calls.release(FakeEventSaveRepository.setSavedOp);
      await settleClient(tester);
      expect(iconButtonLabelled(l10n.eventSaveRemove), findsOneWidget);
    });
  });
}
