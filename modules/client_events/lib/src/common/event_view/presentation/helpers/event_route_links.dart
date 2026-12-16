import 'package:client_events/src/common/event_view/domain/entities/event_map_point.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [uri] in another app; false when no app handles it.
typedef RouteLauncher = Future<bool> Function(Uri uri);

/// The URIs that open [point] as the destination, in the order they are
/// tried (BRQ-14 S3.2): the 2GIS app first, then the device's map app for a
/// phone without 2GIS. The app computes no route, and a URI carries only the
/// destination, never the user's position or an identifier.
List<Uri> routeUris(EventMapPoint point, {TargetPlatform? platform}) {
  final EventMapPoint(:latitude, :longitude) = point;
  final coordinates = '$latitude,$longitude';
  return [
    // 2GIS takes the longitude first; without `from` it starts the route at
    // the user's position.
    Uri.parse(
      'dgis://2gis.ru/routeSearch/rsType/car/to/$longitude,$latitude',
    ),
    switch (platform ?? defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => Uri.https(
        'maps.apple.com',
        '/',
        {'daddr': coordinates},
      ),
      _ => Uri.parse('geo:$coordinates?q=$coordinates'),
    },
  ];
}

/// Opens the route to [point] in the first app that takes it; does nothing
/// when none does: the address text on the page stays.
Future<void> openRoute(
  EventMapPoint point, {
  RouteLauncher launch = _launchExternal,
}) async {
  for (final uri in routeUris(point)) {
    try {
      if (await launch(uri)) return;
    } on Object {
      // No app for this URI: try the next one.
    }
  }
}

Future<bool> _launchExternal(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);
