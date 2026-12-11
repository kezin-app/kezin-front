import 'package:client_events/src/common/event_view/domain/entities/event_catalog_place.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_map_point.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_place_hours.dart';
import 'package:client_events/src/common/event_view/presentation/helpers/event_hours_format.dart';
import 'package:client_events/src/common/event_view/presentation/helpers/event_media.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The catalog place of the event on the shared place card: cover, name,
/// kind, address, the hours of the event date with the access note and the
/// date of the last check, and the number of upcoming events when it is
/// known (BRQ-04 S7 step 6, AC18, R14). The hours are informational.
class EventPagePlaceCard extends StatelessWidget {
  const EventPagePlaceCard({required this.place, this.address, super.key});

  final EventCatalogPlace place;
  final EventMapPoint? address;

  @override
  Widget build(BuildContext context) {
    final hours = place.hours;
    final upcoming = place.upcomingEvents;
    return KezinLocationCard(
      title: place.name,
      kindLabel: place.kindLabel,
      cover: eventImageProvider(
        context,
        place.cover,
        logicalWidth: MediaQuery.sizeOf(context).width,
      ),
      coverAlt: place.cover?.altText,
      address: address?.address,
      hours: hours == null ? null : _hoursText(context, hours),
      activityLabel: upcoming == null
          ? null
          : context.l10n.eventPlaceUpcoming(upcoming),
    );
  }
}

/// "Open 10:00–18:00 · free entry · as of Nov 12", "Closed on this date" or
/// "Hours not specified". Never "checked": the hours are as of a date
/// (BRQ-04 R14).
String _hoursText(BuildContext context, EventPlaceHours hours) {
  final l10n = context.l10n;
  final open = hours.isClosed
      ? l10n.eventPagePlaceHoursClosed
      : hours.intervals.isEmpty
      ? l10n.eventPagePlaceHoursUnknown
      : l10n.eventPagePlaceHoursOpen(hoursIntervalsText(hours.intervals));
  final accessNote = hours.accessNote;
  final base = accessNote == null || accessNote.isEmpty
      ? open
      : '$open · $accessNote';
  final checkedAt = hours.checkedAt;
  return checkedAt == null
      ? base
      : l10n.eventPagePlaceHoursAsOf(base, checkedAt);
}
