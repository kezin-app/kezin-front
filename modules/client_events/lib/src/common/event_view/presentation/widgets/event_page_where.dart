import 'package:client_events/src/common/event_view/domain/entities/event_catalog_place.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_map_point.dart';
import 'package:client_events/src/common/event_view/presentation/widgets/event_page_place_card.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// "Where": the labelled Meeting Point and Event Location with the route
/// button (BRQ-14 S3, AC7), and the catalog place card with the hours of the
/// event date (BRQ-04 S7 step 6). Without any point the section shows the
/// place card only.
///
/// The event editor shows the same section in its editable mode: with
/// [actionLabel] every heading carries that action («Изменить»), which
/// calls [onAction].
class EventPageWhere extends StatelessWidget {
  const EventPageWhere({
    this.location,
    this.meetingPoint,
    this.place,
    this.onRoute,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  /// The Event Location (address and point); null when there is none.
  final EventMapPoint? location;
  final EventMapPoint? meetingPoint;
  final EventCatalogPlace? place;

  /// Opens the route to the given destination in another app.
  final ValueChanged<EventMapPoint>? onRoute;

  /// The action of the headings in the editable mode.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final location = this.location;
    final meeting = meetingPoint;
    final place = this.place;
    final onRoute = this.onRoute;
    // Where people go first: the Meeting Point, else the Event Location.
    final destination = meeting ?? location;
    if (destination == null && place == null) return const SizedBox.shrink();
    final note = meeting?.note;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        if (place != null) ...[
          KezinSectionHeader(
            title: l10n.eventPagePlaceTitle,
            actionLabel: actionLabel,
            onAction: onAction,
          ),
          EventPagePlaceCard(place: place, address: location),
        ],
        if (destination != null) ...[
          KezinSectionHeader(
            title: meeting == null
                ? l10n.eventPageWhereTitle
                : l10n.eventPageMeetingPointTitle,
            actionLabel: actionLabel,
            onAction: onAction,
          ),
          KezinPlaceRoute(
            meetLabel: meeting == null
                ? null
                : note == null || note.isEmpty
                ? l10n.eventPageMeetLabel(meeting.address)
                : l10n.eventPageMeetLabelNote(meeting.address, note),
            visitLabel: location == null
                ? null
                : l10n.eventPageVisitLabel(location.address),
            routeLabel: l10n.eventPageRoute,
            onRoute: onRoute == null ? null : () => onRoute(destination),
          ),
        ],
      ],
    );
  }
}
