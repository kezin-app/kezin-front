import 'dart:async';

import 'package:client_feed/src/common/location/domain/analytics/near_you_events.dart';
import 'package:client_feed/src/common/location/domain/entities/device_location_permission.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_outcome.dart';
import 'package:client_feed/src/common/location/domain/repositories/device_location_repository.dart';
import 'package:core/core.dart';

/// Turns a permission into an outcome: reads the position when allowed,
/// otherwise says what the person needs next. A position that cannot be
/// read falls back like a denial (Story 103.9, D5; BRQ-01 A17).
Future<NearYouOutcome> locateNearYou(
  DeviceLocationRepository location,
  DeviceLocationPermission permission,
) async {
  switch (permission) {
    case DeviceLocationPermission.granted:
      final result = await location.current();
      return result.fold((failure) {
        unawaited(
          Analytics.track(NearYouUseCaseEvent.failure('locate', failure)),
        );
        return const NearYouNeedsDistrict();
      }, NearYouLocated.new);
    case DeviceLocationPermission.serviceOff:
      return const NearYouNeedsDistrict();
    case DeviceLocationPermission.deniedForever:
      return const NearYouNeedsSettings();
    case DeviceLocationPermission.askable:
      return const NearYouNeedsDistrict();
  }
}
