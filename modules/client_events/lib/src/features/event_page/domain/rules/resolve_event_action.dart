import 'package:client_events/src/features/event_page/domain/entities/event_action.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_viewer.dart';
import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/domain/rules/resolve_organizer_attendance.dart';

const _organizerAudience = 'organizer';

/// Decides the action area of an event page from the page ([event]), the
/// viewer's own participation ([mine], null for a guest or while it loads)
/// and the time [now] (BRQ-05 S1-S5, BRQ-01 A1, A2).
///
/// The server sends no `viewer` on the Organizer's own page, so the Organizer
/// is recognised by the page audience, never taken for a guest.
///
/// A guest sees "Join" ("Join waitlist" for a full Open event) and meets the
/// auth wall on tap. A signed-in viewer's button comes from the server's
/// `join_availability`, so the card and the join cannot disagree.
EventAction resolveEventAction({
  required EventPageDetail event,
  required DateTime now,
  MyParticipation? mine,
}) {
  final viewer = event.viewer;
  final relation = event.audience == _organizerAudience
      ? ParticipationRelation.organizer
      : viewer == null
      ? ParticipationRelation.none
      : mine?.relation ?? _relationOf(viewer);
  if (relation == ParticipationRelation.organizer) {
    final attendance = resolveOrganizerAttendance(event: event, now: now);
    return attendance == null
        ? const EventActionNone()
        : EventActionOrganizer(attendance);
  }
  final lifecycle = event.state;
  if (lifecycle == EventLifecycle.completed ||
      lifecycle == EventLifecycle.cancelled) {
    return const EventActionNone();
  }
  final startAt = event.startAt;
  final started = startAt != null && !now.isBefore(startAt);
  if (viewer == null) {
    if (started) return const EventActionNone();
    return event.isFull && event.waitlistOpen
        ? const EventActionJoinWaitlist(isGuest: true)
        : const EventActionJoin(isGuest: true);
  }
  switch (relation) {
    case ParticipationRelation.organizer:
      return const EventActionNone();
    case ParticipationRelation.going:
      final confirmation = mine?.confirmation ?? ConfirmationStatus.none;
      final isConfirmed = confirmation == ConfirmationStatus.confirmed;
      final canConfirm = !started && (mine?.canConfirmAt(now) ?? false);
      return EventActionGoing(
        canConfirm: canConfirm && !isConfirmed,
        isConfirmed: isConfirmed,
        needsReconfirm: confirmation == ConfirmationStatus.reset,
        canLeave: !started,
      );
    case ParticipationRelation.pending:
      return started
          ? const EventActionNone()
          : EventActionRequested(restriction: mine?.restriction);
    case ParticipationRelation.waitlisted:
      return started
          ? const EventActionNone()
          : EventActionWaitlisted(
              position: mine?.waitlistPosition ?? viewer.waitlistPosition,
            );
    case ParticipationRelation.none:
      if (started) return const EventActionNone();
      return switch (viewer.joinAvailability) {
        JoinAvailability.join => const EventActionJoin(isGuest: false),
        JoinAvailability.request => EventActionJoin(
          isGuest: false,
          restriction: mine?.restriction,
        ),
        JoinAvailability.joinWaitlist => const EventActionJoinWaitlist(
          isGuest: false,
        ),
        JoinAvailability.restrictionNotMet => const EventActionRestricted(),
        JoinAvailability.member ||
        JoinAvailability.unavailable => const EventActionNone(),
      };
  }
}

ParticipationRelation _relationOf(EventViewer viewer) =>
    switch (viewer.participationStatus) {
      'going' => ParticipationRelation.going,
      'pending' => ParticipationRelation.pending,
      _ =>
        viewer.waitlistPosition != null
            ? ParticipationRelation.waitlisted
            : ParticipationRelation.none,
    };

/// Whether the viewer is offered the in-app QR scanner (BRQ-06 S1 step 2, A2):
/// a signed-in participant from start - 1 h to end + 2 h, and before the
/// start a user who may still join (the scanner joins and checks in, Story
/// 108.3). Never the Organizer, a guest or a cancelled or ended event.
bool isQrScanOffered({
  required EventPageDetail event,
  required DateTime now,
  MyParticipation? mine,
}) {
  final viewer = event.viewer;
  final start = event.startAt;
  final end = event.endAt;
  if (viewer == null || start == null || end == null) return false;
  if (event.state != EventLifecycle.published) return false;
  if (now.isBefore(start.subtract(qrOpensBeforeStart))) return false;
  if (now.isAfter(end.add(qrClosesAfterEnd))) return false;
  final relation = mine?.relation ?? _relationOf(viewer);
  return switch (relation) {
    ParticipationRelation.going => true,
    ParticipationRelation.none =>
      now.isBefore(start) && viewer.joinAvailability == JoinAvailability.join,
    _ => false,
  };
}
