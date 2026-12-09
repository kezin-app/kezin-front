import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';

/// Whether "Invite" is offered on an event page (BRQ-07 S4, R8): a signed-in
/// viewer, an event that is published and has not started. A Public Event
/// takes invitations from any signed-in user; a Private Event only from its
/// Organizer and its members. The server decides again.
bool canInviteToEvent({
  required EventPageDetail event,
  required DateTime now,
  MyParticipation? mine,
}) {
  final viewer = event.viewer;
  if (event.isGuestView || event.state != EventLifecycle.published) {
    return false;
  }
  final startAt = event.startAt;
  if (startAt == null || !now.isBefore(startAt)) return false;
  if (event.eventType != 'private' || event.isOrganizerView) return true;
  if (viewer == null) return false;
  final relation =
      mine?.relation ??
      (viewer.participationStatus == 'going'
          ? ParticipationRelation.going
          : ParticipationRelation.none);
  return relation == ParticipationRelation.going ||
      relation == ParticipationRelation.organizer;
}
