import 'package:client_events/src/features/event_page/domain/entities/event_action.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_viewer.dart';
import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/domain/entities/reliability_restriction_notice.dart';
import 'package:client_events/src/features/event_page/domain/rules/resolve_event_action.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/event_page_fixtures.dart';

void main() {
  // Two days before the start: nothing to confirm yet.
  final early = fixtureStart.subtract(const Duration(days: 2));
  final withinDay = fixtureStart.subtract(const Duration(hours: 5));
  final afterStart = fixtureStart.add(const Duration(minutes: 1));

  EventAction resolve({
    required DateTime now,
    EventPageDetail? event,
    MyParticipation? mine,
  }) => resolveEventAction(
    event: event ?? eventDetail(),
    now: now,
    mine: mine,
  );

  group('a guest', () {
    test('sees Join on an open event with seats', () {
      expect(
        resolve(now: early),
        const EventActionJoin(isGuest: true),
      );
    });

    test('sees Join waitlist on a full open event', () {
      expect(
        resolve(now: early, event: eventDetail(isFull: true)),
        const EventActionJoinWaitlist(isGuest: true),
      );
    });

    test('sees Join on a full approval event (no waitlist)', () {
      expect(
        resolve(
          now: early,
          event: eventDetail(isFull: true, waitlistOpen: false),
        ),
        const EventActionJoin(isGuest: true),
      );
    });

    test('sees nothing after the start, on an ended or cancelled event', () {
      expect(resolve(now: afterStart), const EventActionNone());
      expect(
        resolve(
          now: early,
          event: eventDetail(state: EventLifecycle.completed),
        ),
        const EventActionNone(),
      );
      expect(
        resolve(
          now: early,
          event: eventDetail(state: EventLifecycle.cancelled),
        ),
        const EventActionNone(),
      );
    });
  });

  group('a signed-in viewer without a relation', () {
    EventAction byAvailability(JoinAvailability availability) => resolve(
      now: early,
      event: eventDetail(viewer: viewerState(joinAvailability: availability)),
    );

    test('follows the server join availability', () {
      expect(
        byAvailability(JoinAvailability.join),
        const EventActionJoin(isGuest: false),
      );
      expect(
        byAvailability(JoinAvailability.request),
        const EventActionJoin(isGuest: false),
      );
      expect(
        byAvailability(JoinAvailability.joinWaitlist),
        const EventActionJoinWaitlist(isGuest: false),
      );
      expect(
        byAvailability(JoinAvailability.restrictionNotMet),
        const EventActionRestricted(),
      );
      expect(
        byAvailability(JoinAvailability.unavailable),
        const EventActionNone(),
      );
    });

    test('a reliability restriction rides on the join (A3, R10)', () {
      const notice = ReliabilityRestrictionNotice(
        decisionId: 'd-1',
        reason: 'Attendance below 50%',
        appealable: true,
      );

      final action = resolve(
        now: early,
        event: eventDetail(
          viewer: viewerState(joinAvailability: JoinAvailability.request),
        ),
        mine: myParticipation(
          joinMode: ParticipationJoinMode.request,
          restriction: notice,
        ),
      );

      expect(
        action,
        const EventActionJoin(isGuest: false, restriction: notice),
      );
    });

    test('nothing is offered after the start', () {
      expect(
        resolve(
          now: afterStart,
          event: eventDetail(viewer: viewerState()),
        ),
        const EventActionNone(),
      );
    });
  });

  group('relations', () {
    final member = eventDetail(
      viewer: viewerState(
        joinAvailability: JoinAvailability.member,
        participationStatus: 'going',
      ),
    );

    test('going without a confirmation window yet', () {
      expect(
        resolve(
          now: early,
          event: member,
          mine: myParticipation(relation: ParticipationRelation.going),
        ),
        const EventActionGoing(
          canConfirm: false,
          isConfirmed: false,
          needsReconfirm: false,
          canLeave: true,
        ),
      );
    });

    test('going inside 24 h: "I\'m coming" is offered (R7, AC9)', () {
      final action = resolve(
        now: withinDay,
        event: member,
        mine: myParticipation(relation: ParticipationRelation.going),
      );

      expect(action, isA<EventActionGoing>());
      expect((action as EventActionGoing).canConfirm, isTrue);
    });

    test('a confirmed participant is not asked again', () {
      final action = resolve(
        now: withinDay,
        event: member,
        mine: myParticipation(
          relation: ParticipationRelation.going,
          confirmation: ConfirmationStatus.confirmed,
        ),
      ) as EventActionGoing;

      expect(action.canConfirm, isFalse);
      expect(action.isConfirmed, isTrue);
    });

    test('a reset confirmation asks to re-confirm (A8)', () {
      final action = resolve(
        now: withinDay,
        event: member,
        mine: myParticipation(
          relation: ParticipationRelation.going,
          confirmation: ConfirmationStatus.reset,
        ),
      ) as EventActionGoing;

      expect(action.canConfirm, isTrue);
      expect(action.needsReconfirm, isTrue);
    });

    test(
      'after the start no confirmation and no Leave (Q-PARTICIPATIONS-5)',
      () {
        final action = resolve(
          now: afterStart,
          event: member,
          mine: myParticipation(relation: ParticipationRelation.going),
        ) as EventActionGoing;

        expect(action.canConfirm, isFalse);
        expect(action.canLeave, isFalse);
      },
    );

    test('the relation is read from the page before the own state loads', () {
      expect(
        resolve(now: early, event: member),
        isA<EventActionGoing>(),
      );
      expect(
        resolve(
          now: early,
          event: eventDetail(
            viewer: viewerState(
              joinAvailability: JoinAvailability.member,
              participationStatus: 'pending',
            ),
          ),
        ),
        const EventActionRequested(),
      );
      expect(
        resolve(
          now: early,
          event: eventDetail(
            viewer: viewerState(
              joinAvailability: JoinAvailability.member,
              waitlistPosition: 3,
            ),
          ),
        ),
        const EventActionWaitlisted(position: 3),
      );
    });

    test('the waitlist position of the own state wins', () {
      expect(
        resolve(
          now: early,
          event: eventDetail(viewer: viewerState(waitlistPosition: 3)),
          mine: myParticipation(
            relation: ParticipationRelation.waitlisted,
            waitlistPosition: 2,
          ),
        ),
        const EventActionWaitlisted(position: 2),
      );
    });

    test('the organizer has no participant action, only attendance', () {
      expect(
        resolve(
          now: early,
          event: eventDetail(viewer: viewerState()),
          mine: myParticipation(relation: ParticipationRelation.organizer),
        ),
        const EventActionOrganizer(
          OrganizerAttendance(
            qr: QrAvailability.notYet,
            checkOff: CheckOffAvailability.notYet,
          ),
        ),
      );
    });

    test('the organizer page has no viewer and is never a guest', () {
      expect(
        resolve(
          now: early,
          event: eventDetail(audience: 'organizer'),
        ),
        const EventActionOrganizer(
          OrganizerAttendance(
            qr: QrAvailability.notYet,
            checkOff: CheckOffAvailability.notYet,
          ),
        ),
      );
    });
  });
}
