import 'package:client_events/src/features/event_page/domain/entities/event_map_point.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared/shared.dart';

/// One place on the map layer: its [point] and the marker that stands on it.
class EventMapMarkerSpec {
  const EventMapMarkerSpec({
    required this.kind,
    required this.point,
    required this.semanticLabel,
  });

  final KezinMapMarkerKind kind;
  final EventMapPoint point;
  final String semanticLabel;
}

/// The package name sent as the tile `User-Agent` (OpenStreetMap tile usage
/// policy): the app, never a person or a device (BRQ-14 R7, AC8).
const mapUserAgentPackageName = 'kz.kezin.app';

/// Tile errors that turn the map into "Map unavailable"; one lost tile does
/// not.
const mapTileErrorLimit = 4;

/// The OpenStreetMap layer of `KezinMapPreview` (BRQ-14 S3): raster tiles
/// and one `KezinMapMarker` per place, camera fitted to the places, no
/// gestures. Tile requests carry only the tile path and the app's
/// `User-Agent`; the user's position is never read. After
/// [mapTileErrorLimit] failed tiles it calls [onUnavailable].
class EventPageMapLayer extends StatefulWidget {
  const EventPageMapLayer({
    required this.markers,
    required this.onUnavailable,
    super.key,
  }) : assert(markers.length > 0, 'A map needs at least one place');

  final List<EventMapMarkerSpec> markers;
  final VoidCallback onUnavailable;

  @override
  State<EventPageMapLayer> createState() => _EventPageMapLayerState();
}

class _EventPageMapLayerState extends State<EventPageMapLayer> {
  int _errors = 0;

  LatLng _latLng(EventMapPoint point) =>
      LatLng(point.latitude, point.longitude);

  void _onTileError(TileImage tile, Object error, StackTrace? stackTrace) {
    _errors++;
    if (_errors == mapTileErrorLimit) widget.onUnavailable();
  }

  @override
  Widget build(BuildContext context) {
    final points = [for (final m in widget.markers) _latLng(m.point)];
    return FlutterMap(
      options: MapOptions(
        initialCenter: points.first,
        initialZoom: 15,
        initialCameraFit: points.length > 1
            ? CameraFit.coordinates(
                coordinates: points,
                padding: const EdgeInsets.all(56),
                maxZoom: 16,
              )
            : null,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.none,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: mapUserAgentPackageName,
          errorTileCallback: _onTileError,
        ),
        MarkerLayer(
          markers: [
            for (final marker in widget.markers)
              Marker(
                point: _latLng(marker.point),
                width: KezinSize.mapMarker,
                height: KezinSize.mapMarker,
                child: KezinMapMarker(
                  kind: marker.kind,
                  semanticLabel: marker.semanticLabel,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
