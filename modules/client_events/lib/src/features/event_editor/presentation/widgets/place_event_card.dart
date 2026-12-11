import 'package:client_events/gen/l10n/client_events_localizations.dart';
import 'package:client_events/src/common/event_view/presentation/helpers/event_media.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/common/time/almaty_wall_time.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_event.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

/// An event of the place page on the shared [KezinEventCard], with the same
/// facts as in the feed (BRQ-03 S1.4; BRQ-04 R24).
class PlaceEventCard extends StatelessWidget {
  const PlaceEventCard({
    required this.event,
    required this.saved,
    required this.onTap,
    required this.onOrganizerTap,
    required this.onSaveChanged,
    super.key,
  });

  final PlaceEvent event;
  final bool saved;
  final VoidCallback onTap;
  final ValueChanged<String> onOrganizerTap;
  final ValueChanged<bool> onSaveChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final start = almatyWallTime(event.startAt);
    final (status, statusLabel) = _status(l10n, event);
    final organizer = event.organizer;
    final rate = organizer?.attendanceRatePercent;
    final participants = event.participants;
    final capacity = event.capacity;
    return KezinEventCard(
      title: event.title,
      dateTime:
          '${DateFormat.MMMd(locale).format(start)} · '
          '${DateFormat.Hm(locale).format(start)}',
      day: DateFormat.d(locale).format(start),
      month: DateFormat.MMM(locale).format(start),
      weekday: DateFormat.E(locale).format(start),
      status: status,
      statusLabel: statusLabel,
      cover: eventImageProvider(
        context,
        event.cover,
        logicalWidth: KezinSize.eventCardMedia.width,
      ),
      coverAlt: event.cover?.altText,
      categoryLabel: event.categoryName,
      restrictionLabel: event.restrictionLabel,
      location: event.locationLabel,
      participants: participants == null || capacity == null
          ? null
          : l10n.eventPageParticipants(participants, capacity),
      organizerName: organizer?.name,
      organizerAvatar: eventImageProvider(
        context,
        organizer?.avatar,
        logicalWidth: KezinAvatarSize.small.dimension,
      ),
      organizerStats: organizer == null
          ? null
          : l10n.eventPlaceEventOrganizerStats(
              organizer.eventsCreated,
              rate == null
                  ? l10n.eventPageOrganizerAttendanceNone
                  : l10n.eventPageOrganizerAttendanceValue(rate),
            ),
      commercialLabel: organizer != null && organizer.isCommercial
          ? l10n.eventPageCommercial
          : null,
      onOrganizerTap: organizer == null
          ? null
          : () => onOrganizerTap(organizer.userId),
      saved: saved,
      onSaveChanged: onSaveChanged,
      onTap: onTap,
    );
  }
}

/// What the viewer is first, then full ("Waitlist") and seats left.
(KezinEventCardStatus, String) _status(
  ClientEventsLocalizations l10n,
  PlaceEvent event,
) {
  final position = event.waitlistPosition;
  final seatsLeft = event.seatsLeft;
  return switch (event.viewerStatus) {
    PlaceEventViewerStatus.going => (
      KezinEventCardStatus.joined,
      l10n.eventActionGoing,
    ),
    PlaceEventViewerStatus.pending => (
      KezinEventCardStatus.requested,
      l10n.eventActionRequested,
    ),
    PlaceEventViewerStatus.waitlisted => (
      KezinEventCardStatus.waitlisted,
      position == null
          ? l10n.eventPlaceEventWaitlist
          : l10n.eventPlaceEventWaitlistPosition(position),
    ),
    PlaceEventViewerStatus.none
        when event.isFull || seatsLeft == null || seatsLeft == 0 =>
      (KezinEventCardStatus.full, l10n.eventPlaceEventWaitlist),
    PlaceEventViewerStatus.none => (
      KezinEventCardStatus.available,
      l10n.eventPageSeatsLeft(seatsLeft ?? 0),
    ),
  };
}
