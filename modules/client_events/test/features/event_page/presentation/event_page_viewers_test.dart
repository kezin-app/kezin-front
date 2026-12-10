import 'package:client_events/client_events.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/event_page_ui_support.dart';

/// One viewer relation to an event: who looks (guest or signed in) and how
/// the fake server's event stands to them.
class _Relation {
  const _Relation(this.name, this.viewer, this.seed);

  final String name;
  final ClientViewer viewer;
  final void Function(FakeEventWorld world) seed;

  @override
  String toString() => name;
}

DateTime _inHours(FakeEventWorld world, int hours) =>
    world.now().add(Duration(hours: hours));

const _signedIn = ClientViewer.signedIn();

final _guest = _Relation(
  'guest',
  ClientViewer.guest,
  (world) => world.seedEvent(),
);
final _guestFull = _Relation(
  'guest, full Open event',
  ClientViewer.guest,
  (world) => world.seedEvent(full: true),
);
final _notMember = _Relation(
  'not a member',
  _signedIn,
  (world) => world.seedEvent(),
);
final _notMemberApproval = _Relation(
  'not a member, Approval event',
  _signedIn,
  (world) => world.seedEvent(joinPolicy: 'approval'),
);
final _notMemberFullOpen = _Relation(
  'not a member, full Open event',
  _signedIn,
  (world) => world.seedEvent(full: true),
);
final _notMemberFullApproval = _Relation(
  'not a member, full Approval event',
  _signedIn,
  (world) => world.seedEvent(joinPolicy: 'approval', full: true),
);
final _notMemberRestricted = _Relation(
  'not a member, restriction not met',
  _signedIn,
  (world) => world.seedEvent(
    restrictionLabel: '25–35',
    viewerMeetsRestriction: false,
  ),
);
final _notMemberReliability = _Relation(
  'not a member, reliability restriction',
  _signedIn,
  (world) => world.seedEvent().reliabilityRestriction = (
    reason: 'Attendance below 50 %',
    appealable: true,
  ),
);
final _invited = _Relation(
  'invited (invitation received)',
  _signedIn,
  (world) => world.seedEvent().invitation = (
    invitationId: 'inv-1',
    senderId: 'u-30',
    senderName: 'Aigerim Sadykova',
  ),
);
final _pending = _Relation(
  'pending request',
  _signedIn,
  (world) => world.seedEvent(
    joinPolicy: 'approval',
    relation: FakeEventRelation.pending,
  ),
);
final _pendingReliability = _Relation(
  'pending request, reliability restriction',
  _signedIn,
  (world) =>
      world.seedEvent(relation: FakeEventRelation.pending)
        ..reliabilityRestriction = (
          reason: 'Attendance below 50 %',
          appealable: true,
        ),
);
final _waitlisted = _Relation(
  'waitlisted',
  _signedIn,
  (world) => world.seedEvent(
    full: true,
    relation: FakeEventRelation.waitlisted,
  ),
);
final _going = _Relation(
  'going',
  _signedIn,
  (world) => world.seedEvent(relation: FakeEventRelation.going),
);
final _goingSoon = _Relation(
  'going, starts in 10 h (confirmation open)',
  _signedIn,
  (world) => world.seedEvent(
    relation: FakeEventRelation.going,
    startAt: _inHours(world, 10),
  ),
);
final _goingConfirmed = _Relation(
  'going, confirmed',
  _signedIn,
  (world) =>
      world
              .seedEvent(
                relation: FakeEventRelation.going,
                startAt: _inHours(world, 10),
              )
              .confirmed =
          true,
);
final _goingReset = _Relation(
  'going, confirmation reset',
  _signedIn,
  (world) =>
      world
              .seedEvent(
                relation: FakeEventRelation.going,
                startAt: _inHours(world, 10),
              )
              .confirmationReset =
          true,
);
final _goingStarted = _Relation(
  'going, event started',
  _signedIn,
  (world) => world.seedEvent(
    relation: FakeEventRelation.going,
    startAt: _inHours(world, -1),
  ),
);
final _organizer = _Relation(
  'organizer',
  _signedIn,
  (world) => world.seedEvent(relation: FakeEventRelation.organizer),
);
final _privateMember = _Relation(
  'member of a Private Event',
  _signedIn,
  (world) => world.seedEvent(
    type: 'private',
    relation: FakeEventRelation.going,
  ),
);
final _privateNoRight = _Relation(
  'not a member of a Private Event',
  _signedIn,
  (world) => world.seedEvent(type: 'private'),
);
final _privateWithRight = _Relation(
  'holder of a private link',
  _signedIn,
  (world) => world.seedEvent(type: 'private').hasJoinRight = true,
);
final _all = [
  _guest,
  _guestFull,
  _notMember,
  _notMemberApproval,
  _notMemberFullOpen,
  _notMemberFullApproval,
  _notMemberRestricted,
  _notMemberReliability,
  _invited,
  _pending,
  _pendingReliability,
  _waitlisted,
  _going,
  _goingSoon,
  _goingConfirmed,
  _goingReset,
  _goingStarted,
  _organizer,
  _privateMember,
  _privateNoRight,
  _privateWithRight,
];

/// Viewers of a Private Event who are not its members: the server sends them
/// no address (BRQ-05 R12, AC14).
final _privateNonMembers = {_privateNoRight, _privateWithRight};

final _members = {
  _going,
  _goingSoon,
  _goingConfirmed,
  _goingReset,
  _goingStarted,
  _organizer,
  _privateMember,
};

/// The matrix of the event page: what every viewer relation sees, from
/// BRQ-05 S1-S6, A1-A3, R7, R11, R12, BRQ-03 A5, BRQ-07 S4, BRQ-09 S1,
/// BRQ-08 S3. A row lists the relations that see it; for all others it must
/// be absent from the widget tree.
List<ShownWhen<_Relation>> _rows(ClientEventsLocalizations l10n) => [
  ShownWhen(
    'Join',
    brq: 'BRQ-05 S1, S2, A1, A3; BRQ-07 R3',
    when: {
      _guest,
      _notMember,
      _notMemberApproval,
      _notMemberFullApproval,
      _notMemberReliability,
      _invited,
      _privateWithRight,
    },
    finder: () => buttonLabelled(l10n.eventActionJoin),
  ),
  ShownWhen(
    'Join waitlist',
    brq: 'BRQ-05 S3, BRQ-01 A3',
    when: {_guestFull, _notMemberFullOpen},
    finder: () => buttonLabelled(l10n.eventActionJoinWaitlist),
  ),
  ShownWhen(
    'Restriction not met text',
    brq: 'BRQ-05 A2, AC3',
    when: {_notMemberRestricted},
    finder: () => textOf(l10n.eventActionRestrictedWith('25–35')),
  ),
  ShownWhen(
    'Request sent',
    brq: 'BRQ-05 S2 step 1',
    when: {_pending, _pendingReliability},
    finder: () => textOf(l10n.eventActionRequested),
  ),
  ShownWhen(
    'Cancel request',
    brq: 'BRQ-05 S2 step 3, AC15',
    when: {_pending, _pendingReliability},
    finder: () => buttonLabelled(l10n.eventActionCancelRequest),
  ),
  ShownWhen(
    'Reliability reason',
    brq: 'BRQ-05 A3, R10, AC4',
    when: {_notMemberReliability, _pendingReliability},
    finder: () => textOf(
      l10n.eventActionRestrictionNotice('Attendance below 50 %'),
    ),
  ),
  ShownWhen(
    'Appeal',
    brq: 'BRQ-05 A3, R10, AC4',
    when: {_notMemberReliability, _pendingReliability},
    finder: () => buttonLabelled(l10n.eventActionAppeal),
  ),
  ShownWhen(
    'Waitlist position',
    brq: 'BRQ-05 S3 step 1',
    when: {_waitlisted},
    finder: () => textOf(l10n.eventActionWaitlistedPosition(2)),
  ),
  ShownWhen(
    'Leave waitlist',
    brq: 'BRQ-05 S3',
    when: {_waitlisted},
    finder: () => buttonLabelled(l10n.eventActionLeaveWaitlist),
  ),
  ShownWhen(
    'You are going',
    brq: 'BRQ-05 S1 step 2, AC1',
    when: {
      _going,
      _goingSoon,
      _goingReset,
      _goingStarted,
      _privateMember,
    },
    finder: () => textOf(l10n.eventActionGoing),
  ),
  ShownWhen(
    'You are going, confirmed',
    brq: 'BRQ-05 S4 step 2',
    when: {_goingConfirmed},
    finder: () => textOf(l10n.eventActionGoingConfirmed),
  ),
  ShownWhen(
    "I'm coming",
    brq: 'BRQ-05 S4, R7, AC9',
    when: {_goingSoon},
    finder: () => buttonLabelled(l10n.eventActionConfirm),
  ),
  ShownWhen(
    'Confirm again',
    brq: 'BRQ-05 A8, 4.6',
    when: {_goingReset},
    finder: () => buttonLabelled(l10n.eventActionReconfirm),
  ),
  ShownWhen(
    'Leave',
    brq: 'BRQ-05 S5',
    when: {
      _going,
      _goingSoon,
      _goingConfirmed,
      _goingReset,
      _privateMember,
    },
    finder: () => buttonLabelled(l10n.eventActionLeave),
  ),
  ShownWhen(
    'Participants section',
    brq: 'BRQ-05 S6, R11, AC13',
    when: _members,
    finder: () => textOf(l10n.eventMembersTitle),
  ),
  ShownWhen(
    'Chat entry',
    brq: 'BRQ-09 S1, A1, A2',
    when: _members,
    finder: () => buttonLabelled(l10n.eventPageChatEntry),
  ),
  ShownWhen(
    'Add to calendar',
    brq: 'BRQ-08 S3, AC8',
    when: _members,
    finder: () => buttonLabelled(l10n.eventCalendarAdd),
  ),
  ShownWhen(
    'Invitation notice',
    brq: 'BRQ-07 S4 steps 2-4',
    when: {_invited},
    finder: () => textOf(l10n.invitationFrom('Aigerim Sadykova')),
  ),
  ShownWhen(
    'Decline invitation',
    brq: 'BRQ-07 S4 step 3, R9, AC13',
    when: {_invited},
    finder: () => buttonLabelled(l10n.invitationDecline),
  ),
  ShownWhen(
    'Report invitation',
    brq: 'BRQ-07 S4 step 4, R10, AC12',
    when: {_invited},
    finder: () => buttonLabelled(l10n.invitationReport),
  ),
  ShownWhen(
    "Organizer's Participants button",
    brq: 'BRQ-04 S8, R15',
    when: {_organizer},
    finder: () => buttonLabelled(l10n.eventOrganizerButton),
  ),
  ShownWhen(
    "Organizer's Actions button",
    brq: 'BRQ-04 S8, R15',
    when: {_organizer},
    finder: () => buttonLabelled(l10n.eventActionsButton),
  ),
  ShownWhen(
    'Event Location address',
    brq: 'BRQ-05 S6, R12, AC14; BRQ-07 R6, AC10',
    when: _all.toSet().difference(_privateNonMembers),
    finder: () => find.textContaining('Kok-Zhailau trail head'),
  ),
  ShownWhen(
    'Meeting Point address',
    brq: 'BRQ-05 S6, R12, AC14; BRQ-07 R6, AC10',
    when: _all.toSet().difference(_privateNonMembers),
    finder: () => find.textContaining('Medeu parking'),
  ),
  ShownWhen(
    'Event title',
    brq: 'BRQ-03 A8, BRQ-07 R6',
    when: _all.toSet(),
    finder: () => find.text('Sunday hike to Kok-Zhailau'),
  ),
];

/// Save is the viewer's own: every viewer but the Organizer, guest included
/// (BRQ-03 A5: a guest's tap opens the auth wall).
List<ShownWhen<_Relation>> _saveRows(ClientEventsLocalizations l10n) => [
  ShownWhen(
    'Save',
    brq: 'BRQ-03 S1.4, A5',
    when: {
      for (final relation in _all)
        if (relation != _organizer) relation,
    },
    finder: () => iconButtonLabelled(l10n.eventSaveAdd),
  ),
];

void main() {
  for (final locale in const [Locale('en'), Locale('ru')]) {
    final l10n = l10nOf(locale);
    group('event page viewers (${locale.languageCode})', () {
      for (final relation in _all) {
        testWidgets('${relation.name} sees exactly what BRQ-05 allows', (
          tester,
        ) async {
          final env = await ClientFakeEnvironment.create(
            viewer: relation.viewer,
          );
          addTearDown(env.dispose);
          relation.seed(eventWorld);
          await pumpClientRoutes(
            tester,
            routes: eventPageRoutes,
            path: '/event/e-1',
            locale: locale,
          );
          expectShownWhen(_rows(l10n), relation);
          if (relation != _organizer) {
            expectShownWhen(_saveRows(l10n), relation);
          }
          expect(
            find.text(l10n.eventPageNotFoundTitle),
            findsNothing,
            reason: 'an event the viewer may see never shows "not found"',
          );
          expect(env.apiRequestsWithoutFake, isEmpty);
        });
      }
    });
  }

  testWidgets('a guest on a Private Event is sent no address', (tester) async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    eventWorld.seedEvent(type: 'private');
    await pumpClientRoutes(
      tester,
      routes: eventPageRoutes,
      path: '/event/e-1',
    );
    expect(find.text('Sunday hike to Kok-Zhailau'), findsWidgets);
    expect(find.textContaining('Kok-Zhailau trail head'), findsNothing);
    expect(find.textContaining('Medeu parking'), findsNothing);
    expect(
      find.text(l10nOf(const Locale('en')).eventMembersTitle),
      findsNothing,
    );
  });
}
