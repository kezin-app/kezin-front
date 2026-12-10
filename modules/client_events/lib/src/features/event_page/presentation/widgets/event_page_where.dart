import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_map_point.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_map_layer.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_place_card.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Builds the map layer of the event page for the places it shows; the
/// screen leaves it null to use the OpenStreetMap layer, tests replace it.
typedef EventMapLayerBuilder = Widget Function(
  BuildContext context,
  List<EventMapMarkerSpec> markers,
  VoidCallback onUnavailable,
);

/// "Where": the map with two distinct labelled markers, the Meeting Point
/// and the Event Location (BRQ-14 S3.1, AC7), the route button, the OSM
/// attribution, and the catalog place card with the hours of the event
/// date (BRQ-04 S7 step 6). If the map provider is down the address text
/// stays (BRQ-14 A5). Without any point the section shows the place card
/// only.
class EventPageWhere extends StatefulWidget {
  const EventPageWhere({
    required this.event,
    this.mapLayerBuilder,
    this.onRoute,
    this.onAttributionTap,
    super.key,
  });

  final EventPageDetail event;
  final EventMapLayerBuilder? mapLayerBuilder;

  /// Opens the device's map app with the given destination.
  final ValueChanged<EventMapPoint>? onRoute;
  final VoidCallback? onAttributionTap;

  @override
  State<EventPageWhere> createState() => _EventPageWhereState();
}

class _EventPageWhereState extends State<EventPageWhere> {
  bool _mapUnavailable = false;

  void _onMapUnavailable() {
    if (mounted && !_mapUnavailable) setState(() => _mapUnavailable = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final event = widget.event;
    final location = event.location;
    final meeting = event.meetingPoint;
    final place = event.place;
    final onRoute = widget.onRoute;
    if (location == null && meeting == null && place == null) {
      return const SizedBox.shrink();
    }
    // Where people go first: the Meeting Point, else the Event Location.
    final destination = meeting ?? location;
    final markers = [
      if (meeting != null)
        EventMapMarkerSpec(
          kind: KezinMapMarkerKind.meet,
          point: meeting,
          semanticLabel: l10n.eventPageMeetMarker,
        ),
      if (location != null)
        EventMapMarkerSpec(
          kind: KezinMapMarkerKind.visit,
          point: location,
          semanticLabel: l10n.eventPageVisitMarker,
        ),
    ];
    final note = meeting?.note;
    final titleStyle = context.kezinText.titleLarge?.copyWith(
      color: context.kezinColors.onSurface,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        if (place != null) ...[
          Semantics(
            header: true,
            child: Text(l10n.eventPagePlaceTitle, style: titleStyle),
          ),
          EventPagePlaceCard(place: place, address: location),
        ],
        if (markers.isNotEmpty) ...[
          Semantics(
            header: true,
            child: Text(
              meeting == null
                  ? l10n.eventPageWhereTitle
                  : l10n.eventPageMeetingPointTitle,
              style: titleStyle,
            ),
          ),
          KezinMapPreview(
            target: switch ((meeting != null, location != null)) {
              (true, true) => KezinMapTarget.both,
              (true, false) => KezinMapTarget.meet,
              _ => KezinMapTarget.visit,
            },
            map: _mapUnavailable
                ? null
                : widget.mapLayerBuilder?.call(
                        context,
                        markers,
                        _onMapUnavailable,
                      ) ??
                      EventPageMapLayer(
                        markers: markers,
                        onUnavailable: _onMapUnavailable,
                      ),
            meetLabel: meeting == null
                ? null
                : note == null || note.isEmpty
                ? l10n.eventPageMeetLabel(meeting.address)
                : l10n.eventPageMeetLabelNote(meeting.address, note),
            visitLabel: location == null
                ? null
                : l10n.eventPageVisitLabel(location.address),
            routeLabel: l10n.eventPageRoute,
            onRoute: onRoute == null || destination == null
                ? null
                : () => onRoute(destination),
            onAttributionTap: widget.onAttributionTap,
          ),
        ],
      ],
    );
  }
}
