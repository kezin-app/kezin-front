import 'dart:async';

import 'package:client_events/src/common/event_view/domain/entities/event_map_point.dart';
import 'package:client_events/src/common/event_view/presentation/helpers/event_map_links.dart';
import 'package:client_events/src/common/event_view/presentation/widgets/event_page_map_layer.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The map point of a place (BRQ-04 S7.3) with "Route", which opens the
/// device's map app (BRQ-14 S3.3). Without tiles the address stays (A5).
class PlaceMap extends StatefulWidget {
  const PlaceMap({required this.point, super.key});

  final EventMapPoint point;

  @override
  State<PlaceMap> createState() => _PlaceMapState();
}

class _PlaceMapState extends State<PlaceMap> {
  bool _unavailable = false;

  void _onUnavailable() {
    if (mounted && !_unavailable) setState(() => _unavailable = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinMapPreview(
      target: KezinMapTarget.visit,
      map: _unavailable
          ? null
          : EventPageMapLayer(
              markers: [
                EventMapMarkerSpec(
                  kind: KezinMapMarkerKind.visit,
                  point: widget.point,
                  semanticLabel: l10n.eventPageVisitMarker,
                ),
              ],
              onUnavailable: _onUnavailable,
            ),
      visitLabel: widget.point.address,
      routeLabel: l10n.eventPageRoute,
      onRoute: () => unawaited(openRoute(widget.point)),
      onAttributionTap: () => unawaited(openMapAttribution()),
    );
  }
}
