import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../support/event_page_ui_support.dart';

const _member = ClientViewer.signedIn();
const _en = Locale('en');

FakeEvent _event() => seededEvent();

void main() {
  group('a guest on the event page (BRQ-05 A1, BRQ-01 S2, AC4, BRQ-03 A5)', () {
    testWidgets('Join opens the auth wall with the join action and sends '
        'nothing', (tester) async {
      final l10n = l10nOf(_en);
      final shell = await openEventPage(tester, viewer: ClientViewer.guest);
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoin));
      expect(shell.authWallRequested, isTrue);
      expect(
        shell.pendingIntents.single,
        const PendingAction(
          type: PendingAction.joinEventType,
          eventId: 'e-1',
        ),
      );
      expect(callsOf(FakeParticipationRemoteDataSource.joinOp), 0);
      expect(callsOf(FakeParticipationRemoteDataSource.getMineOp), 0);
      expect(_event().relation, FakeEventRelation.none);
    });

    testWidgets('Join waitlist of a full event opens the auth wall with the '
        'join action and takes no place', (tester) async {
      final l10n = l10nOf(_en);
      final shell = await openEventPage(
        tester,
        viewer: ClientViewer.guest,
        seed: (world) => world.seedEvent(full: true),
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoinWaitlist));
      expect(shell.authWallRequested, isTrue);
      expect(
        shell.pendingIntents.single,
        const PendingAction(
          type: PendingAction.joinEventType,
          eventId: 'e-1',
        ),
      );
      expect(callsOf(FakeParticipationRemoteDataSource.joinWaitlistOp), 0);
      expect(_event().relation, FakeEventRelation.none);
    });

    testWidgets('Save opens the auth wall with the save action and saves '
        'nothing', (tester) async {
      final l10n = l10nOf(_en);
      final shell = await openEventPage(tester, viewer: ClientViewer.guest);
      await tapAndSettle(tester, iconButtonLabelled(l10n.eventSaveAdd));
      expect(shell.authWallRequested, isTrue);
      expect(
        shell.pendingIntents.single,
        const PendingAction(
          type: PendingAction.saveEventType,
          eventId: 'e-1',
        ),
      );
      expect(callsOf(FakeEventSaveRepository.setSavedOp), 0);
    });

    testWidgets('never asks the server for the members or its own '
        'participation', (tester) async {
      await openEventPage(tester, viewer: ClientViewer.guest);
      expect(callsOf(FakeEventMembersRepository.listOp), 0);
      expect(callsOf(FakeParticipationRemoteDataSource.getMineOp), 0);
    });
  });

  group('join (BRQ-05 S1, S2, AC1, AC2)', () {
    testWidgets('an Open event: "You are going", the seat is taken, one '
        'request with one key', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(tester, viewer: _member);
      final before = _event().joinedCount;
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoin));
      expect(textOf(l10n.eventActionGoing), findsOneWidget);
      expect(buttonLabelled(l10n.eventActionJoin), findsNothing);
      expect(textOf(l10n.eventMembersTitle), findsOneWidget);
      expect(_event().joinedCount, before + 1);
      expect(eventWorld.joinKeys, hasLength(1));
    });

    testWidgets('an Approval event: "Request sent", seats unchanged', (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(joinPolicy: 'approval'),
      );
      final before = _event().joinedCount;
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoin));
      expect(textOf(l10n.eventActionRequested), findsOneWidget);
      expect(buttonLabelled(l10n.eventActionCancelRequest), findsOneWidget);
      expect(textOf(l10n.eventMembersTitle), findsNothing);
      expect(_event().joinedCount, before);
      expect(_event().relation, FakeEventRelation.pending);
    });

    testWidgets('a reliability restriction turns an Open event into a '
        'request and shows the reason with Appeal', (tester) async {
      final l10n = l10nOf(_en);
      final shell = await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent().reliabilityRestriction = (
          reason: 'Attendance below 50 %',
          appealable: true,
        ),
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoin));
      expect(_event().relation, FakeEventRelation.pending);
      expect(textOf(l10n.eventActionRequested), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionAppeal));
      expect(
        shell.pushedPaths.any((path) => path.contains('appeal')),
        isTrue,
        reason: 'Appeal opens the appeal of the decision (BRQ-05 R10)',
      );
    });

    testWidgets('the event filled up meanwhile: told so, the page offers the '
        'waitlist', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(tester, viewer: _member);
      FakeCallControl.instance.failNext(
        FakeParticipationRemoteDataSource.joinOp,
        statusCode: 409,
        errorCode: 'EVENT_FULL',
      );
      _event().capacity = _event().joinedCount + 1;
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoin));
      expect(snackbar, findsOneWidget);
      expect(buttonLabelled(l10n.eventActionJoinWaitlist), findsOneWidget);
      expect(buttonLabelled(l10n.eventActionJoin), findsNothing);
    });

    testWidgets('no network: nothing is sent, Snackbar with Retry, Retry '
        'sends the same action', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(tester, viewer: _member);
      FakeCallControl.instance.failNextOffline(
        FakeParticipationRemoteDataSource.joinOp,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoin));
      expect(snackbar, findsOneWidget);
      expect(_event().relation, FakeEventRelation.none);
      await tapAndSettle(tester, find.text(l10n.eventActionRetry));
      expect(_event().relation, FakeEventRelation.going);
      expect(callsOf(FakeParticipationRemoteDataSource.joinOp), 2);
    });

    testWidgets('the server refuses a restriction the page did not know '
        'about: Snackbar, nothing changes', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(tester, viewer: _member);
      _event().viewerMeetsRestriction = false;
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoin));
      expect(snackbar, findsOneWidget);
      expect(_event().relation, FakeEventRelation.none);
    });

    testWidgets('a gender-restricted event asks the gender once, privately, '
        'then joins', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent().genderRestricted = true,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoin));
      expect(textOf(l10n.eventActionGenderTitle), findsOneWidget);
      expect(_event().relation, FakeEventRelation.none);
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionGenderFemale));
      expect(eventWorld.declaredGenders, ['female']);
      expect(_event().relation, FakeEventRelation.going);
    });

    testWidgets('a join less than 24 h before the start asks for the '
        'confirmation right away (BRQ-05 A9)', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(
          startAt: world.now().add(const Duration(hours: 5)),
        ),
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoin));
      expect(textOf(l10n.eventActionConfirmPromptTitle), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionConfirm).last);
      expect(_event().confirmed, isTrue);
      expect(textOf(l10n.eventActionGoingConfirmed), findsOneWidget);
    });
  });

  group('the checks before a first join (BRQ-05 4.3, BRQ-01 FR-011)', () {
    testWidgets('phone not verified: the prompt opens; cancelling sends '
        'nothing', (tester) async {
      final l10n = l10nOf(_en);
      final shell = await openEventPage(
        tester,
        viewer: const ClientViewer.signedIn(phoneVerified: false),
      );
      shell.phoneVerificationAnswer = false;
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoin));
      expect(shell.phoneVerificationPrompts, 1);
      expect(callsOf(FakeParticipationRemoteDataSource.joinOp), 0);
      expect(_event().relation, FakeEventRelation.none);
      expect(buttonLabelled(l10n.eventActionJoin), findsOneWidget);
    });

    testWidgets('phone not verified: verifying lets the join go through', (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      final shell = await openEventPage(
        tester,
        viewer: const ClientViewer.signedIn(phoneVerified: false),
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoin));
      expect(shell.phoneVerificationPrompts, 1);
      expect(_event().relation, FakeEventRelation.going);
    });

    testWidgets('risk acknowledgment not given: declining sends nothing', (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      final shell = await openEventPage(
        tester,
        viewer: const ClientViewer.signedIn(participantRiskAcknowledged: false),
      );
      shell.riskAcknowledgmentAnswer = false;
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoin));
      expect(shell.riskAcknowledgmentPrompts, [AcknowledgmentKind.participant]);
      expect(callsOf(FakeParticipationRemoteDataSource.joinOp), 0);
      expect(_event().relation, FakeEventRelation.none);
    });

    testWidgets('risk acknowledgment not given: accepting lets the join go '
        'through', (tester) async {
      final l10n = l10nOf(_en);
      final shell = await openEventPage(
        tester,
        viewer: const ClientViewer.signedIn(participantRiskAcknowledged: false),
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoin));
      expect(shell.riskAcknowledgmentPrompts, [AcknowledgmentKind.participant]);
      expect(_event().relation, FakeEventRelation.going);
    });
  });

  group('request, waitlist, confirm and leave', () {
    testWidgets(
      'Cancel request: the page shows Join again (BRQ-05 S2 step 3)',
      (tester) async {
        final l10n = l10nOf(_en);
        await openEventPage(
          tester,
          viewer: _member,
          seed: (world) => world.seedEvent(
            joinPolicy: 'approval',
            relation: FakeEventRelation.pending,
          ),
        );
        await tapAndSettle(
          tester,
          buttonLabelled(l10n.eventActionCancelRequest),
        );
        expect(buttonLabelled(l10n.eventActionJoin), findsOneWidget);
        expect(textOf(l10n.eventActionRequested), findsNothing);
        expect(_event().relation, FakeEventRelation.none);
      },
    );

    testWidgets('a request decided meanwhile is not an error: the page '
        'reloads', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(
          joinPolicy: 'approval',
          relation: FakeEventRelation.pending,
        ),
      );
      _event().relation = FakeEventRelation.going;
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionCancelRequest));
      expect(textOf(l10n.eventActionGoing), findsOneWidget);
    });

    testWidgets('Join waitlist shows the position, Leave waitlist takes it '
        'back (BRQ-05 S3)', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(full: true).waitlistAhead = 3,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoinWaitlist));
      expect(textOf(l10n.eventActionWaitlistedPosition(4)), findsOneWidget);
      expect(textOf(l10n.eventMembersTitle), findsNothing);
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionLeaveWaitlist));
      expect(buttonLabelled(l10n.eventActionJoinWaitlist), findsOneWidget);
      expect(_event().relation, FakeEventRelation.none);
    });

    testWidgets("I'm coming inside the window confirms (BRQ-05 S4, AC9)", (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(
          relation: FakeEventRelation.going,
          startAt: world.now().add(const Duration(hours: 20)),
        ),
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionConfirm));
      expect(textOf(l10n.eventActionGoingConfirmed), findsOneWidget);
      expect(buttonLabelled(l10n.eventActionConfirm), findsNothing);
      expect(_event().confirmed, isTrue);
    });

    testWidgets('more than 24 h before the start there is no "I\'m coming" '
        '(BRQ-05 AC9)', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(
          relation: FakeEventRelation.going,
          startAt: world.now().add(const Duration(hours: 30)),
        ),
      );
      expect(buttonLabelled(l10n.eventActionConfirm), findsNothing);
      expect(buttonLabelled(l10n.eventActionLeave), findsOneWidget);
    });

    testWidgets('Leave asks first: cancelling changes nothing and sends '
        'nothing', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(relation: FakeEventRelation.going),
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionLeave));
      expect(textOf(l10n.eventLeaveTitle), findsOneWidget);
      expect(textOf(l10n.eventLeaveSeatFreed), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.eventLeaveCancel));
      expect(callsOf(FakeParticipationRemoteDataSource.leaveOp), 0);
      expect(_event().relation, FakeEventRelation.going);
      expect(textOf(l10n.eventActionGoing), findsOneWidget);
    });

    testWidgets('Leave: the page shows the non-member view, the list is '
        'gone (BRQ-05 S5, A11)', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(relation: FakeEventRelation.going),
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionLeave));
      await tapAndSettle(tester, buttonLabelled(l10n.eventLeaveConfirm).last);
      expect(buttonLabelled(l10n.eventActionJoin), findsOneWidget);
      expect(textOf(l10n.eventMembersTitle), findsNothing);
      expect(buttonLabelled(l10n.eventPageChatEntry), findsNothing);
      expect(buttonLabelled(l10n.eventCalendarAdd), findsNothing);
      expect(_event().relation, FakeEventRelation.none);
    });

    testWidgets('leaving a Private Event takes the address away at once '
        '(BRQ-05 A11, AC14)', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(
          type: 'private',
          relation: FakeEventRelation.going,
        ),
      );
      expect(find.textContaining('Medeu parking'), findsWidgets);
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionLeave));
      expect(textOf(l10n.eventLeavePrivateNote), findsNothing);
      expect(find.textContaining(l10n.eventLeavePrivateNote), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.eventLeaveConfirm).last);
      expect(find.textContaining('Medeu parking'), findsNothing);
      expect(find.textContaining('Kok-Zhailau trail head'), findsNothing);
    });

    testWidgets('less than 2 h before the start the dialog says the leave is '
        'recorded privately (BRQ-05 S5, R9)', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(
          relation: FakeEventRelation.going,
          startAt: world.now().add(const Duration(minutes: 90)),
        ),
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionLeave));
      expect(textOf(l10n.eventLeaveLateWithdrawal), findsOneWidget);
      expect(textOf(l10n.eventLeaveSeatFreed), findsNothing);
    });

    testWidgets('after the Organizer moved the event the dialog says the '
        'leave has no impact (BRQ-05 A8, AC12)', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) =>
            world
                    .seedEvent(
                      relation: FakeEventRelation.going,
                      startAt: world.now().add(const Duration(hours: 10)),
                    )
                    .confirmationReset =
                true,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionLeave));
      expect(textOf(l10n.eventLeaveNoImpact), findsOneWidget);
    });
  });

  group('direct paths the viewer may not open (BRQ-11 R6, AC7, BRQ-05 A4)', () {
    testWidgets('an Organizer who blocked the viewer: "Event not found", no '
        'content, no hint', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent().blockedByOrganizer = true,
      );
      expect(textOf(l10n.eventPageNotFoundTitle), findsOneWidget);
      expect(find.text('Sunday hike to Kok-Zhailau'), findsNothing);
      expect(find.textContaining('Kok-Zhailau trail head'), findsNothing);
      expect(buttonLabelled(l10n.eventActionJoin), findsNothing);
      expect(iconButtonLabelled(l10n.eventSaveAdd), findsNothing);
      expect(
        find.textContaining('block', findRichText: true),
        findsNothing,
        reason: 'the block is never revealed',
      );
    });

    testWidgets('a blocked viewer sees the same answer as for an event that '
        'does not exist', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(eventId: 'other'),
      );
      expect(textOf(l10n.eventPageNotFoundTitle), findsOneWidget);
      expect(textOf(l10n.eventPageNotFoundDescription), findsOneWidget);
    });
  });

  group('save (BRQ-03 S1.4, spec 104.8)', () {
    testWidgets('the icon flips at once, saves and unsaves', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(tester, viewer: _member);
      await tapAndSettle(tester, iconButtonLabelled(l10n.eventSaveAdd));
      expect(iconButtonLabelled(l10n.eventSaveRemove), findsOneWidget);
      expect(_event().isSaved, isTrue);
      await tapAndSettle(tester, iconButtonLabelled(l10n.eventSaveRemove));
      expect(iconButtonLabelled(l10n.eventSaveAdd), findsOneWidget);
      expect(_event().isSaved, isFalse);
    });

    testWidgets('a saved event opens with the filled icon', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent().isSaved = true,
      );
      expect(iconButtonLabelled(l10n.eventSaveRemove), findsOneWidget);
    });

    testWidgets('a failed save reverts the icon and shows a Snackbar', (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      await openEventPage(tester, viewer: _member);
      FakeCallControl.instance.failNext(
        FakeEventSaveRepository.setSavedOp,
      );
      await tapAndSettle(tester, iconButtonLabelled(l10n.eventSaveAdd));
      expect(iconButtonLabelled(l10n.eventSaveAdd), findsOneWidget);
      expect(snackbar, findsOneWidget);
      expect(textOf(l10n.eventSaveFailedAdd), findsOneWidget);
      expect(_event().isSaved, isFalse);
    });
  });

  group('the More menu (BRQ-07 S1, S4, BRQ-11 S1)', () {
    Future<void> openMenu(WidgetTester tester) async {
      await tapAndSettle(
        tester,
        iconButtonLabelled(l10nOf(_en).eventPageMenu),
      );
    }

    testWidgets('a guest: Share and Report, no Invite', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(tester, viewer: ClientViewer.guest);
      await openMenu(tester);
      expect(find.text(l10n.eventShare), findsOneWidget);
      expect(find.text(l10n.eventPageReport), findsOneWidget);
      expect(find.text(l10n.eventInvite), findsNothing);
    });

    testWidgets('a signed-in viewer of a Public Event: Share, Invite, Report', (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      await openEventPage(tester, viewer: _member);
      await openMenu(tester);
      expect(find.text(l10n.eventShare), findsOneWidget);
      expect(find.text(l10n.eventInvite), findsOneWidget);
      expect(find.text(l10n.eventPageReport), findsOneWidget);
    });

    testWidgets('a non-member of a Private Event cannot invite (BRQ-07 4.3)', (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(type: 'private').hasJoinRight = true,
      );
      await openMenu(tester);
      expect(find.text(l10n.eventShare), findsOneWidget);
      expect(find.text(l10n.eventInvite), findsNothing);
    });

    testWidgets('a member of a Private Event can invite', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(
          type: 'private',
          relation: FakeEventRelation.going,
        ),
      );
      await openMenu(tester);
      expect(find.text(l10n.eventInvite), findsOneWidget);
    });

    testWidgets('no invitation once the event started (BRQ-07 4.3)', (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(
          startAt: world.now().subtract(const Duration(hours: 1)),
        ),
      );
      await openMenu(tester);
      expect(find.text(l10n.eventInvite), findsNothing);
    });

    testWidgets('the Organizer: Share and Invite, never Report', (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(relation: FakeEventRelation.organizer),
      );
      await openMenu(tester);
      expect(find.text(l10n.eventShare), findsOneWidget);
      expect(find.text(l10n.eventPageReport), findsNothing);
    });

    testWidgets('Invite opens the invite screen by path', (tester) async {
      final l10n = l10nOf(_en);
      final shell = await openEventPage(tester, viewer: _member);
      await openMenu(tester);
      await tapAndSettle(tester, find.text(l10n.eventInvite));
      expect(
        shell.pushedPaths,
        contains(ClientEventsPaths.inviteUsersOf('e-1')),
      );
    });

    testWidgets('Report opens the report form for the event', (tester) async {
      final l10n = l10nOf(_en);
      final shell = await openEventPage(tester, viewer: _member);
      await openMenu(tester);
      await tapAndSettle(tester, find.text(l10n.eventPageReport));
      expect(shell.pushedPaths.single, contains('e-1'));
    });
  });

  group('Share (BRQ-07 S1, R1, R4, AC1-AC3)', () {
    testWidgets('a guest shares the public link and nothing is asked of the '
        'server', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(tester, viewer: ClientViewer.guest);
      await tapAndSettle(tester, iconButtonLabelled(l10n.eventPageMenu));
      await tapAndSettle(tester, find.text(l10n.eventShare));
      final shared = sl<FakeSystemShare>().shared.single;
      expect(shared.text, contains('/e/e-1'));
      expect(callsOf(FakeInvitationRemoteDataSource.getSharePayloadOp), 0);
    });

    testWidgets('a signed-in viewer shares the server text of a Public Event '
        'with the address', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(tester, viewer: _member);
      await tapAndSettle(tester, iconButtonLabelled(l10n.eventPageMenu));
      await tapAndSettle(tester, find.text(l10n.eventShare));
      final shared = sl<FakeSystemShare>().shared.single;
      expect(shared.text, contains('Sunday hike to Kok-Zhailau'));
      expect(shared.text, contains('Kok-Zhailau trail head'));
    });

    testWidgets('the Organizer of a Private Event shares the private link and '
        'no address', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(
          type: 'private',
          relation: FakeEventRelation.organizer,
        ),
      );
      sl<FakeInvitationRemoteDataSource>().seedLink('e-1');
      await tapAndSettle(tester, iconButtonLabelled(l10n.eventPageMenu));
      await tapAndSettle(tester, find.text(l10n.eventShare));
      final shared = sl<FakeSystemShare>().shared.single;
      expect(shared.text, contains('/i/tok-'));
      expect(shared.text, isNot(contains('Medeu parking')));
      expect(shared.text, isNot(contains('Kok-Zhailau trail head')));
    });

    testWidgets('a Private Event without a link: the Organizer is offered to '
        'create one', (tester) async {
      final l10n = l10nOf(_en);
      final shell = await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(
          type: 'private',
          relation: FakeEventRelation.organizer,
        ),
      );
      await tapAndSettle(tester, iconButtonLabelled(l10n.eventPageMenu));
      await tapAndSettle(tester, find.text(l10n.eventShare));
      expect(sl<FakeSystemShare>().shared, isEmpty);
      expect(textOf(l10n.eventShareNoLinkTitle), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.eventShareCreateLink));
      expect(
        shell.pushedPaths,
        contains(ClientEventsPaths.privateLinkOf('e-1')),
      );
    });

    testWidgets('a Private Event without a link: a member is told to ask the '
        'Organizer (BRQ-07 A1)', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(
          type: 'private',
          relation: FakeEventRelation.going,
        ),
      );
      await tapAndSettle(tester, iconButtonLabelled(l10n.eventPageMenu));
      await tapAndSettle(tester, find.text(l10n.eventShare));
      expect(sl<FakeSystemShare>().shared, isEmpty);
      expect(textOf(l10n.eventShareAskOrganizer), findsOneWidget);
    });
  });

  group('Add to calendar (BRQ-08 S3, A8, R5, R6, AC8, AC9)', () {
    testWidgets('hands the title, time, link and address to the OS dialog', (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(relation: FakeEventRelation.going),
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventCalendarAdd));
      final entry = sl<FakeDeviceCalendar>().entries.single;
      expect(entry.title, 'Sunday hike to Kok-Zhailau');
      expect(entry.startAt.toUtc(), _event().startAt.toUtc());
      expect(entry.endAt.toUtc(), _event().endAt.toUtc());
      expect(entry.link, contains('e-1'));
      expect(entry.location, contains('Medeu parking'));
      expect(textOf(l10n.eventCalendarAdded), findsOneWidget);
    });

    testWidgets('calendar access denied: an explanation, the page goes on', (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(relation: FakeEventRelation.going),
      );
      sl<FakeDeviceCalendar>().saves = false;
      await tapAndSettle(tester, buttonLabelled(l10n.eventCalendarAdd));
      expect(textOf(l10n.eventCalendarNotAdded), findsOneWidget);
      expect(buttonLabelled(l10n.eventCalendarAdd), findsOneWidget);
      expect(textOf(l10n.eventActionGoing), findsOneWidget);
    });
  });

  group('the invitation notice (BRQ-07 S4, R9, R10, AC12, AC13)', () {
    FakeEvent seedInvited(FakeEventWorld world) =>
        world.seedEvent()
          ..invitation = (
            invitationId: 'inv-1',
            senderId: 'u-30',
            senderName: 'Aigerim Sadykova',
          );

    testWidgets('Decline removes the notice silently', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(tester, viewer: _member, seed: seedInvited);
      await tapAndSettle(tester, buttonLabelled(l10n.invitationDecline));
      expect(find.textContaining('Aigerim Sadykova'), findsNothing);
      expect(buttonLabelled(l10n.invitationDecline), findsNothing);
      expect(snackbar, findsNothing, reason: 'nothing is told about a decline');
      expect(sl<FakeInvitationRemoteDataSource>().declined, ['inv-1']);
      expect(buttonLabelled(l10n.eventActionJoin), findsOneWidget);
    });

    testWidgets('Report files a case without a form and shows its number', (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      await openEventPage(tester, viewer: _member, seed: seedInvited);
      await tapAndSettle(tester, buttonLabelled(l10n.invitationReport));
      expect(buttonLabelled(l10n.invitationReport), findsNothing);
      expect(textOf(l10n.invitationReported('KZ-0001')), findsOneWidget);
      expect(sl<FakeInvitationRemoteDataSource>().reported, ['inv-1']);
    });

    testWidgets('Report offers to block the sender', (tester) async {
      final l10n = l10nOf(_en);
      final shell = await openEventPage(
        tester,
        viewer: _member,
        seed: seedInvited,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.invitationReport));
      await tapAndSettle(tester, find.text(l10n.invitationBlockSender));
      expect(shell.pushedPaths.single, contains('u-30'));
    });

    testWidgets('an invitation that is gone disappears like a declined one', (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      await openEventPage(tester, viewer: _member, seed: seedInvited);
      _event().invitation = null;
      await tapAndSettle(tester, buttonLabelled(l10n.invitationDecline));
      expect(buttonLabelled(l10n.invitationDecline), findsNothing);
    });
  });

  group("the Organizer's actions (BRQ-04 S8, R15, A22; BRQ-07 AC14)", () {
    Future<void> openActions(WidgetTester tester) => tapAndSettle(
      tester,
      buttonLabelled(l10nOf(_en).eventActionsButton),
    );

    testWidgets('a Public Event: Edit, Duplicate and Cancel, no invite link '
        'row', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(relation: FakeEventRelation.organizer),
      );
      await openActions(tester);
      expect(find.text(l10n.eventActionEdit), findsOneWidget);
      expect(find.text(l10n.eventActionDuplicate), findsOneWidget);
      expect(find.text(l10n.eventCancelAction), findsOneWidget);
      expect(find.text(l10n.privateLinkTitle), findsNothing);
    });

    testWidgets('a Private Event before its start: the invite link row opens '
        'the private link screen', (tester) async {
      final l10n = l10nOf(_en);
      final shell = await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(
          type: 'private',
          relation: FakeEventRelation.organizer,
        ),
      );
      await openActions(tester);
      expect(find.text(l10n.privateLinkTitle), findsOneWidget);
      await tapAndSettle(tester, find.text(l10n.privateLinkTitle));
      expect(
        shell.pushedPaths,
        contains(ClientEventsPaths.privateLinkOf('e-1')),
      );
    });

    testWidgets('a Private Event that started has no invite link row (A22)', (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(
          type: 'private',
          relation: FakeEventRelation.organizer,
          startAt: world.now().subtract(const Duration(hours: 1)),
        ),
      );
      // The bar is not offered for a started event by the requirements; the
      // row must in any case not be there.
      if (buttonLabelled(l10n.eventActionsButton).evaluate().isNotEmpty) {
        await openActions(tester);
      }
      expect(find.text(l10n.privateLinkTitle), findsNothing);
    });
  });

  group('the participants section (BRQ-05 S6, R11, AC13)', () {
    testWidgets('lists the Organizer first, then the members, names only', (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(relation: FakeEventRelation.going),
      );
      expect(find.text('Aida Nur'), findsWidgets);
      expect(find.text('Dana Seitkali'), findsOneWidget);
      expect(find.text('Marat Omarov'), findsOneWidget);
      expect(find.text(l10n.eventMembersOrganizer), findsOneWidget);
    });

    testWidgets('a non-member is shown no name of any participant', (
      tester,
    ) async {
      await openEventPage(tester, viewer: _member);
      expect(find.text('Dana Seitkali'), findsNothing);
      expect(find.text('Marat Omarov'), findsNothing);
      expect(find.text('Lena Petrova'), findsNothing);
    });

    testWidgets('a guest is shown no name of any participant', (tester) async {
      await openEventPage(tester, viewer: ClientViewer.guest);
      expect(find.text('Dana Seitkali'), findsNothing);
    });

    testWidgets('tapping a person opens the profile by path', (tester) async {
      final shell = await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(relation: FakeEventRelation.going),
      );
      await tapAndSettle(tester, find.text('Dana Seitkali'));
      expect(shell.pushedPaths.single, contains('u-2'));
    });

    testWidgets('more than 100 people: Show more appends the next page', (
      tester,
    ) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(
          relation: FakeEventRelation.going,
          capacity: 400,
          others: [
            for (var i = 0; i < 120; i++)
              (userId: 'p-$i', name: 'Person number $i'),
          ],
        ),
      );
      expect(find.text('Person number 0'), findsOneWidget);
      expect(find.text('Person number 119'), findsNothing);
      await tapAndSettle(tester, buttonLabelled(l10n.eventMembersShowMore));
      expect(sl<FakeEventMembersRepository>().pages, [1, 2]);
      expect(find.text('Person number 119'), findsOneWidget);
    });

    testWidgets('a failed list shows the error with a retry and keeps the '
        'page', (tester) async {
      final l10n = l10nOf(_en);
      await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(relation: FakeEventRelation.going),
        arrange: () => FakeCallControl.instance.failNext(
          FakeEventMembersRepository.listOp,
        ),
      );
      expect(textOf(l10n.eventMembersTitle), findsOneWidget);
      expect(find.text('Dana Seitkali'), findsNothing);
      expect(textOf(l10n.eventActionGoing), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.eventPageRetry));
      expect(find.text('Dana Seitkali'), findsOneWidget);
    });
  });

  group('the chat entry (BRQ-09 S1)', () {
    testWidgets('opens the event chat by path', (tester) async {
      final l10n = l10nOf(_en);
      final shell = await openEventPage(
        tester,
        viewer: _member,
        seed: (world) => world.seedEvent(relation: FakeEventRelation.going),
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventPageChatEntry));
      expect(shell.pushedPaths.single, ClientChatsPaths.chatOf('e-1'));
    });
  });

  group('the page in Russian', () {
    testWidgets('joining an Open event reads «Вы идёте»', (tester) async {
      const ru = Locale('ru');
      final l10n = l10nOf(ru);
      await openEventPage(tester, viewer: _member, locale: ru);
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoin));
      expect(textOf(l10n.eventActionGoing), findsOneWidget);
    });
  });
}
