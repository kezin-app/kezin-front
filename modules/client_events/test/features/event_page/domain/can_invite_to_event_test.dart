import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_viewer.dart';
import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/domain/rules/can_invite_to_event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 2, 10);
  const viewer = EventViewer(
    isSaved: false,
    joinAvailability: JoinAvailability.join,
  );

  EventPageDetail event({
    EventViewer? viewer = viewer,
    EventLifecycle state = EventLifecycle.published,
    DateTime? startAt,
    String type = 'public',
    String audience = '',
  }) => EventPageDetail(
    eventId: 'e-1',
    title: 'Chess in the park',
    state: state,
    languages: const ['ru'],
    photos: const [],
    startAt: startAt ?? DateTime.utc(2026, 12, 5, 10),
    viewer: viewer,
    eventType: type,
    audience: audience,
  );

  MyParticipation mine(ParticipationRelation relation) => MyParticipation(
    eventId: 'e-1',
    relation: relation,
    joinMode: ParticipationJoinMode.instant,
  );

  test('the Organizer, whose page carries no viewer, can invite', () {
    for (final type in ['public', 'private']) {
      expect(
        canInviteToEvent(
          event: event(viewer: null, type: type, audience: 'organizer'),
          now: now,
        ),
        isTrue,
      );
    }
  });

  test('the Organizer page is not a guest view', () {
    final own = event(viewer: null, audience: 'organizer');
    expect(own.isOrganizerView, isTrue);
    expect(own.isGuestView, isFalse);
    expect(event(viewer: null).isGuestView, isTrue);
    expect(event().isGuestView, isFalse);
  });

  test('a guest cannot invite', () {
    expect(canInviteToEvent(event: event(viewer: null), now: now), isFalse);
  });

  test('any signed-in user invites to a Public Event before its start', () {
    expect(canInviteToEvent(event: event(), now: now), isTrue);
  });

  test('a started, cancelled or completed event takes no invitations', () {
    expect(
      canInviteToEvent(
        event: event(startAt: DateTime.utc(2026, 12, 2, 9)),
        now: now,
      ),
      isFalse,
    );
    expect(
      canInviteToEvent(
        event: event(state: EventLifecycle.cancelled),
        now: now,
      ),
      isFalse,
    );
  });

  test('a Private Event takes invitations from members and the Organizer', () {
    final privateEvent = event(type: 'private');
    expect(canInviteToEvent(event: privateEvent, now: now), isFalse);
    expect(
      canInviteToEvent(
        event: privateEvent,
        mine: mine(ParticipationRelation.none),
        now: now,
      ),
      isFalse,
    );
    expect(
      canInviteToEvent(
        event: privateEvent,
        mine: mine(ParticipationRelation.going),
        now: now,
      ),
      isTrue,
    );
    expect(
      canInviteToEvent(
        event: privateEvent,
        mine: mine(ParticipationRelation.organizer),
        now: now,
      ),
      isTrue,
    );
  });
}
