import 'dart:async';

import 'package:client_events/src/features/event_page/domain/entities/event_map_point.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// The OpenStreetMap copyright page, behind the map attribution (BRQ-14
/// S3.4).
final Uri openStreetMapCopyright = Uri.parse(
  'https://www.openstreetmap.org/copyright',
);

/// The URI that opens the device's map app with [point] as the destination
/// (BRQ-14 S3.3): Kezin computes no route, and the URI carries only the
/// destination, never the user's position or an identifier.
Uri routeUri(EventMapPoint point, {TargetPlatform? platform}) {
  final coordinates = '${point.latitude},${point.longitude}';
  return switch (platform ?? defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS => Uri.https(
      'maps.apple.com',
      '/',
      {'daddr': coordinates},
    ),
    _ => Uri.parse('geo:$coordinates?q=$coordinates'),
  };
}

/// Opens the map app on [point]; does nothing when no app handles it.
Future<void> openRoute(EventMapPoint point) async {
  try {
    await launchUrl(routeUri(point), mode: LaunchMode.externalApplication);
  } on Object {
    // No map app: the address text on the page stays.
  }
}

/// Opens the OpenStreetMap copyright page in the browser.
Future<void> openMapAttribution() async {
  try {
    await launchUrl(
      openStreetMapCopyright,
      mode: LaunchMode.externalApplication,
    );
  } on Object {
    // Nothing to open.
  }
}
